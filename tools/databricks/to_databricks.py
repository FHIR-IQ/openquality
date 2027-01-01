"""SPIKE. Translates a measure's published SQL (the part DuckDB and PostgreSQL share) to Databricks SQL.

sqlglot does the syntax. The rules here cover what it leaves alone: what date
arithmetic means. In the published text a date minus a date is a number of days.
"""
import re

import sqlglot
from sqlglot import exp
from sqlglot.optimizer.annotate_types import annotate_types
from sqlglot.optimizer.qualify import qualify

DATE = exp.DataType.Type.DATE


def years_between(later, earlier):
    """Completed years, as PostgreSQL's AGE counts them. A 29 February birthday has not come on 28 February."""
    return sqlglot.parse_one(
        f"(YEAR({later}) - YEAR({earlier}) - CASE WHEN DATE_FORMAT({later}, 'MMdd') < DATE_FORMAT({earlier}, 'MMdd') THEN 1 ELSE 0 END)",
        read="databricks",
    )


def spread_interval(node):
    """d + CASE .. THEN INTERVAL a .. becomes CASE .. THEN d + INTERVAL a .., because one CASE cannot mix months and days."""
    if isinstance(node, (exp.Add, exp.Sub)):
        case = node.expression.unnest()
        if isinstance(case, exp.Case) and any(isinstance(i.args["true"], exp.Interval) for i in case.args["ifs"]):
            case = case.copy()
            for branch in case.args["ifs"]:
                branch.set("true", type(node)(this=node.this.copy(), expression=branch.args["true"]))
            if case.args.get("default"):
                case.set("default", type(node)(this=node.this.copy(), expression=case.args["default"]))
            return exp.paren(case)
    return node


def shorten_reach(tree):
    """Spark lets a subquery read only the query directly around it. Where the query in between already says
    mid.x = far.x, the inner query can read mid.x instead and mean the same."""
    for select in list(tree.find_all(exp.Select)):
        own = {s.alias_or_name for s in sources(select)}
        middle = select.parent_select
        if not middle or not middle.args.get("where"):
            continue
        near = {s.alias_or_name for s in sources(middle)}
        same = {}
        for term in middle.args["where"].this.flatten() if isinstance(middle.args["where"].this, exp.And) else [middle.args["where"].this]:
            if isinstance(term, exp.EQ) and isinstance(term.left, exp.Column) and isinstance(term.right, exp.Column):
                for here, far in ((term.left, term.right), (term.right, term.left)):
                    if here.table in near and far.table not in near:
                        same[(far.table, far.name)] = here
        for column in list(select.find_all(exp.Column)):
            if column.parent_select is select and column.table not in own | near and (column.table, column.name) in same:
                column.replace(same[(column.table, column.name)].copy())


def sources(select):
    clause = select.args.get("from_") or select.args.get("from")
    return ([clause.this] if clause else []) + [j.this for j in select.args.get("joins") or []]


def is_days_between(node):
    return node.this.is_type(DATE) and node.expression.is_type(DATE)


def translate(sql, schema):
    sql = re.sub(r"\bgenerate_series\(([^()]*)\)", r"EXPLODE(SEQUENCE(\1))", sql, flags=re.I)
    tree = sqlglot.parse_one(sql, read="postgres")
    tree = qualify(tree, schema=schema, dialect="postgres", quote_identifiers=False, validate_qualify_columns=False)
    tree = annotate_types(tree, schema=schema, dialect="postgres")
    # sqlglot gives GREATEST and LEAST no type, which hides that a later subtraction is between dates.
    for node in list(tree.find_all(exp.Greatest, exp.Least)):
        if node.this.is_type(DATE) and not isinstance(node.parent, exp.Cast):
            node.replace(exp.cast(node.copy(), "DATE"))
    tree = annotate_types(tree, schema=schema, dialect="postgres", overwrite_types=True)
    # Innermost first, working the types out again each time: in (a - b + 1) - (c - d) the outer sides are numbers.
    while inner := [n for n in tree.find_all(exp.Sub) if is_days_between(n) and not any(is_days_between(m) for m in n.find_all(exp.Sub) if m is not n)]:
        for node in inner:
            node.replace(exp.DateDiff(this=node.this.copy(), expression=node.expression.copy(), unit=exp.var("DAY")))
        tree = annotate_types(tree, schema=schema, dialect="postgres", overwrite_types=True)
    for node in list(tree.find_all(exp.Extract)):
        age = node.expression
        if isinstance(age, exp.Anonymous) and age.name.upper() == "AGE":
            node.replace(years_between(*(a.sql("databricks") for a in age.expressions)))
    for node in list(tree.find_all(exp.RegexpReplace)):
        node.set("modifiers", None)
    for cte in tree.find_all(exp.CTE):
        cte.set("materialized", None)
    shorten_reach(tree)
    return tree.transform(spread_interval).sql("databricks")
