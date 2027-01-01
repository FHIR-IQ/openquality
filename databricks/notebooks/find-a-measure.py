# Databricks notebook source
# MAGIC %md
# MAGIC # Find a quality measure and read it
# MAGIC
# MAGIC This notebook looks up one measure: its terms, its CQL, the value sets it needs, what people
# MAGIC have learned about it, and its synthetic test patients.
# MAGIC
# MAGIC **Read the notices first.** Open Quality is not a measure steward and asserts no license for 52
# MAGIC of the 71 packages. Some notices limit commercial use. Nothing here is a real performance result.
# MAGIC
# MAGIC Set `catalog` to the name you gave this listing when you installed it.

# COMMAND ----------

dbutils.widgets.text("catalog", "open_quality_measures")
dbutils.widgets.text("measure", "CMS122FHIR")
spark.sql(f"USE CATALOG `{dbutils.widgets.get('catalog')}`")
spark.sql("USE SCHEMA measures")
found = spark.sql(
    "SELECT id, version, title, steward FROM packages WHERE array_contains(identifiers, :measure)",
    args={"measure": dbutils.widgets.get("measure")},
)
package = found.first()
assert package, "No package has that identifier. Try: SELECT id, title, identifiers FROM packages"
print(package.title, package.version, sep="\n")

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

display(spark.sql("SELECT title, type, status, summary, page FROM known_issues WHERE measure_id = :id ORDER BY id", args={"id": package.id}))

# COMMAND ----------

# MAGIC %md
# MAGIC ## Its logic

# COMMAND ----------

for file in spark.sql("SELECT path, text FROM files WHERE package_id = :id AND type = 'cql'", args={"id": package.id}).collect():
    print(file.path, file.text, sep="\n\n")

# COMMAND ----------

# MAGIC %md
# MAGIC ## Value sets to load
# MAGIC
# MAGIC These are identifiers only, for the measure and every shared library it uses. Get the codes from
# MAGIC [VSAC](https://vsac.nlm.nih.gov) with your own account.

# COMMAND ----------

display(spark.sql("""
WITH RECURSIVE needed(id) AS (
  SELECT :id
  UNION ALL
  SELECT d.library_id FROM dependencies d JOIN needed n ON d.package_id = n.id
)
SELECT DISTINCT oid, url, value_set_version FROM value_set_references
WHERE package_id IN (SELECT id FROM needed) ORDER BY oid
""", args={"id": package.id}))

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
