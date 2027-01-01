"""SPIKE. Answers the same JSON lines as spark-server.py, on a Databricks SQL warehouse.

Each job is one SELECT with its tables as inline VALUES, so nothing is created in the workspace.
usage: warehouse-server.py <cli profile> <warehouse id>
"""
import json
import re
import subprocess
import sys
import tempfile
import time

from to_databricks import translate

PROFILE, WAREHOUSE = sys.argv[1:3]


def api(method, path, body=None):
    with tempfile.NamedTemporaryFile("w", suffix=".json") as file:
        args = ["databricks", "api", method, path, "-p", PROFILE]
        if body is not None:
            json.dump(body, file)
            file.flush()
            args += ["--json", f"@{file.name}"]
        done = subprocess.run(args, capture_output=True, text=True)
    if done.returncode:
        raise RuntimeError(done.stderr.strip()[:300])
    return json.loads(done.stdout)


def run(sql):
    answer = api("post", "/api/2.0/sql/statements", {"warehouse_id": WAREHOUSE, "statement": sql, "wait_timeout": "50s"})
    while answer["status"]["state"] in ("PENDING", "RUNNING"):
        time.sleep(2)
        answer = api("get", f"/api/2.0/sql/statements/{answer['statement_id']}")
    if answer["status"]["state"] != "SUCCEEDED":
        raise RuntimeError(answer["status"].get("error", {}).get("message", answer["status"]["state"])[:400])
    if answer["manifest"].get("truncated") or answer["manifest"].get("total_chunk_count", 1) > 1:
        raise RuntimeError("the result came back in parts")
    names = [c["name"] for c in answer["manifest"]["schema"]["columns"]]
    return [dict(zip(names, row)) for row in answer["result"].get("data_array", [])]


def one_statement(job):
    tables = ",\n".join(re.sub(r"^CREATE OR REPLACE TEMPORARY VIEW (\w+) AS (.*)$", r"\1 AS (\2)", s, flags=re.S) for s in job["statements"])
    query = translate(job["query"], job["schema"])
    match = re.match(r"WITH (RECURSIVE )?", query)
    if not match:
        return f"WITH {tables}\n{query}"
    return f"WITH {match.group(1) or ''}{tables},\n{query[match.end():]}"


for line in sys.stdin:
    try:
        answer = {"rows": run(one_statement(json.loads(line)))}
    except Exception as error:
        answer = {"error": f"{type(error).__name__}: {str(error)}"}
    print(json.dumps(answer), flush=True)
