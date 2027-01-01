"""SPIKE. Runs on sqlglot alone: python -m unittest tools/databricks/test_to_databricks.py"""
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from to_databricks import translate  # noqa: E402

SCHEMA = {"t": {"a": "DATE", "b": "DATE", "c": "DATE", "d": "DATE", "n": "INT", "s": "VARCHAR", "id": "VARCHAR"}}


class Translate(unittest.TestCase):
    def check(self, sql, *parts, absent=()):
        out = translate(sql, SCHEMA)
        for part in parts:
            self.assertIn(part, out)
        for part in absent:
            self.assertNotIn(part, out)

    def test_days_between_dates(self):
        self.check("SELECT a - b <= 30 AS x FROM t", "DATEDIFF(DAY, t.b, t.a) <= 30")

    def test_a_number_of_days_is_not_a_date(self):
        out = translate("SELECT (a - b + 1) - (c - d) AS x FROM t", SCHEMA)
        self.assertEqual(out.count("DATEDIFF"), 2)

    def test_date_less_a_number_stays(self):
        self.check("SELECT a - n AS x FROM t", "t.a - t.n", absent=["DATEDIFF"])

    def test_case_of_intervals_is_spread(self):
        self.check("SELECT a + CASE n WHEN 4 THEN INTERVAL '1 year' ELSE INTERVAL '1 day' END AS x FROM t",
                   "THEN t.a + INTERVAL '1' YEAR", "ELSE t.a + INTERVAL '1' DAY")

    def test_age_is_exact_on_leap_days(self):
        self.check("SELECT EXTRACT(YEAR FROM AGE(a, b)) AS x FROM t", "DATE_FORMAT(t.a, 'MMdd') < DATE_FORMAT(t.b, 'MMdd')", absent=["AGE("])

    def test_reference_two_levels_out(self):
        sql = ("SELECT 1 AS x FROM t AS o WHERE NOT EXISTS (SELECT 1 FROM t AS m WHERE m.id = o.id "
               "AND NOT EXISTS (SELECT 1 FROM t AS i WHERE i.id = o.id))")
        self.check(sql, "i.id = m.id", "m.id = o.id")

    def test_reference_two_levels_out_is_left_when_nothing_proves_it_equal(self):
        sql = ("SELECT 1 AS x FROM t AS o WHERE NOT EXISTS (SELECT 1 FROM t AS m WHERE m.n = 1 "
               "AND NOT EXISTS (SELECT 1 FROM t AS i WHERE i.id = o.id))")
        self.check(sql, "i.id = o.id")


if __name__ == "__main__":
    unittest.main()
