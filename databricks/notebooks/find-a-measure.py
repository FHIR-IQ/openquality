# Databricks notebook source
# MAGIC %md
# MAGIC # Find a quality measure and read it
# MAGIC
# MAGIC This notebook looks up one measure: its terms, its CQL, the value sets it needs, what people
# MAGIC have learned about it, and its synthetic test patients.
# MAGIC
# MAGIC **Read the notices first.** Open Quality is not a measure steward and asserts no license for 52
# MAGIC of the 71 packages. Some notices limit commercial use. Nothing here is a real performance result,
# MAGIC and nothing here is claimed to be valid or accurate. Use it at your own risk.
# MAGIC
# MAGIC `catalog` starts as the name Databricks suggests when you install this listing. Change it if you
# MAGIC chose another. Run it on serverless compute or Databricks Runtime 17.0 or later. It is Python, so
# MAGIC it does not run on a SQL warehouse.

# COMMAND ----------

dbutils.widgets.text("catalog", "fhir_iq_open_quality_measures")
dbutils.widgets.text("measure", "CMS122FHIR")
dbutils.widgets.text("package_id", "cms/diabetes-glycemic-status-assessment-greater-than-9")
spark.sql(f"USE CATALOG `{dbutils.widgets.get('catalog')}`")
spark.sql("USE SCHEMA measures")

# More than one package can carry the same measure, each with its own terms.
display(spark.sql(
    "SELECT id, version, title, steward, license FROM packages WHERE kind = 'measure' AND "
    "(array_contains(identifiers, :measure) OR contains(lower(title), lower(:measure))) ORDER BY id",
    args={"measure": dbutils.widgets.get("measure")},
))

# COMMAND ----------

# MAGIC %md
# MAGIC Put the `id` you want from that list in `package_id`. Everything below is about that package.

# COMMAND ----------

package = spark.sql("SELECT id, version, title FROM packages WHERE id = :id", args={"id": dbutils.widgets.get("package_id")}).first()
assert package, "No package has that id. Choose one from the list above."
print(package.id, package.title, package.version, sep="\n")

# COMMAND ----------

# The package and every shared library it uses, directly or through another library.
needed = [row.id for row in spark.sql("""
WITH RECURSIVE needed(id) AS (
  SELECT :id
  UNION ALL
  SELECT d.library_id FROM dependencies d JOIN needed n ON d.package_id = n.id
)
SELECT DISTINCT id FROM needed ORDER BY id
""", args={"id": package.id}).collect()]

# COMMAND ----------

# MAGIC %md
# MAGIC ## What are its terms?

# COMMAND ----------

import json

terms = spark.sql(
    "SELECT license, rights_statement, notices, relationship, modifications, source_commit FROM packages WHERE id = :id",
    args={"id": package.id},
).first()
print("License field:", terms.license)
print(terms.rights_statement)
print("Compared with upstream:", terms.relationship, *terms.modifications, sep="\n- ")
for notice in json.loads(terms.notices):
    print(f"\n--- {notice['field']} in {notice['path']}\n{notice['text']}")

# COMMAND ----------

# MAGIC %md
# MAGIC ## What do people need to know before using it?

# COMMAND ----------

# Entries with a scope are about CQL or the whole collection, so they can apply to any measure.
display(spark.sql(
    "SELECT coalesce(measure_id, scope) AS about, title, type, status, summary, page FROM known_issues "
    "WHERE measure_id = :id OR scope IS NOT NULL ORDER BY scope NULLS FIRST, id",
    args={"id": package.id},
))

# COMMAND ----------

# MAGIC %md
# MAGIC ## Its logic
# MAGIC
# MAGIC The measure's own code comes first, then the shared libraries it uses. Exclusions are often
# MAGIC defined in a library. Most measures are CQL. The SQL on FHIR example has a view definition instead.

# COMMAND ----------

for file in spark.sql(
    "SELECT package_id, path, text FROM files WHERE array_contains(:needed, package_id) AND type IN ('cql', 'sql-on-fhir/ViewDefinition') ORDER BY package_id <> :id, package_id, path",
    args={"id": package.id, "needed": needed},
).collect():
    print(f"=== {file.package_id}: {file.path}", file.text, sep="\n\n")

# COMMAND ----------

# MAGIC %md
# MAGIC ## Value sets to load
# MAGIC
# MAGIC These are identifiers only, for the measure and every shared library it uses. Get the codes from
# MAGIC [VSAC](https://vsac.nlm.nih.gov) with your own account.

# COMMAND ----------

display(spark.sql(
    "SELECT DISTINCT oid, url, value_set_version FROM value_set_references WHERE array_contains(:needed, package_id) ORDER BY oid, url",
    args={"needed": needed},
))

# COMMAND ----------

# MAGIC %md
# MAGIC ## Synthetic test patients
# MAGIC
# MAGIC `expected_counts` is what each case should give. It is not the result of a run.

# COMMAND ----------

display(spark.sql("SELECT case_name, description, expected_counts, not_compared_reason FROM test_cases WHERE package_id = :id ORDER BY case_name", args={"id": package.id}))

# COMMAND ----------

# MAGIC %md
# MAGIC Questions or corrections: [openquality.us](https://openquality.us) or
# MAGIC [GitHub](https://github.com/FHIR-IQ/openquality/issues). Do not send patient data.
