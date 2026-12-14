import tomllib
import unittest
from pathlib import Path

from mono_ledger import db, parser

HERE = Path(__file__).parent
SELECTORS = tomllib.loads((HERE.parent / "config.example.toml").read_text(encoding="utf-8"))["mf"]["selectors"]
HTML = (HERE / "fixture_cf.html").read_text(encoding="utf-8")


class ParserTest(unittest.TestCase):
    def test_parse_rows(self):
        rows, warnings = parser.parse_cf_page(HTML, SELECTORS, 2026, 10)
        self.assertEqual([r["id"] for r in rows], ["1001", "1002", "1003"])
        self.assertEqual(rows[0]["date"], "2026-10-02")
        self.assertEqual(rows[0]["amount"], -12800)
        self.assertEqual(rows[0]["institution"], "楽天カード")
        self.assertEqual(rows[2]["is_transfer"], 1)
        self.assertEqual(rows[2]["is_target"], 0)
        self.assertEqual(len(warnings), 1)

    def test_year_rollover(self):
        self.assertEqual(parser.parse_date("12/31(水)", 2027, 1), "2026-12-31")

    def test_month_total(self):
        self.assertEqual(parser.parse_month_total(HTML, "#month-total"), -15080)
        self.assertIsNone(parser.parse_month_total(HTML, ""))

    def test_fallback_id_is_stable(self):
        row = {"date": "2026-10-01", "content": "x", "amount": -1, "institution": "y"}
        self.assertEqual(parser.fallback_id(row), parser.fallback_id(dict(row)))


class DbTest(unittest.TestCase):
    def setUp(self):
        self.conn = db.connect(Path(":memory:"))
        self.rows, _ = parser.parse_cf_page(HTML, SELECTORS, 2026, 10)

    def test_upsert_dedupes_and_keeps_reason_memo(self):
        self.assertEqual(db.upsert_expenses(self.conn, self.rows), 3)
        self.conn.execute("UPDATE expenses SET reason_memo = '壊れたため' WHERE id = '1001'")
        self.rows[0]["category_middle"] = "PC"
        self.assertEqual(db.upsert_expenses(self.conn, self.rows), 0)
        memo, mid = self.conn.execute(
            "SELECT reason_memo, category_middle FROM expenses WHERE id = '1001'").fetchone()
        self.assertEqual((memo, mid), ("壊れたため", "PC"))

    def test_consecutive_failures(self):
        db.log_fetch(self.conn, "error", None)
        db.log_fetch(self.conn, "ok", 3)
        db.log_fetch(self.conn, "error", None)
        db.log_fetch(self.conn, "login_expired", None)
        self.assertEqual(db.consecutive_failures(self.conn), 2)


if __name__ == "__main__":
    unittest.main()
