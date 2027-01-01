"""SPIKE. Reads {"statements", "query"} as JSON lines and answers each with {"rows"} or {"error"}."""
import json
import sys
import tempfile

from pyspark.sql import SparkSession

from to_databricks import translate

spark = (
    SparkSession.builder.master("local[2]")
    .config("spark.ui.enabled", "false")
    .config("spark.driver.memory", "2g")
    .config("spark.driver.bindAddress", "127.0.0.1")
    .config("spark.driver.host", "127.0.0.1")
    .config("spark.sql.shuffle.partitions", "1")
    .config("spark.sql.session.timeZone", "UTC")
    .config("spark.sql.ansi.enabled", "true")
    .config("spark.sql.warehouse.dir", tempfile.mkdtemp())
    .getOrCreate()
)
spark.sparkContext.setLogLevel("OFF")
for line in sys.stdin:
    job = json.loads(line)
    try:
        for statement in job["statements"]:
            spark.sql(statement)
        answer = {"rows": [row.asDict() for row in spark.sql(translate(job["query"], job["schema"])).collect()]}
    except Exception as error:  # the message goes back to the caller, which reports the package as blocked
        cause = getattr(error, "java_exception", None)
        while cause is not None and cause.getCause() is not None:
            cause = cause.getCause()
        answer = {"error": f"{str(cause)[:200]} | {type(error).__name__}: {str(error).strip()[:400]}"}
    print(json.dumps(answer, default=str), flush=True)
spark.stop()
