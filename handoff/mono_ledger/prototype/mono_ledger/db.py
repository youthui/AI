import sqlite3
from datetime import datetime
from pathlib import Path

SCHEMA = """
CREATE TABLE IF NOT EXISTS expenses (
    id              TEXT PRIMARY KEY,
    date            TEXT NOT NULL,
    content         TEXT,
    amount          INTEGER NOT NULL,
    institution     TEXT,
    category_large  TEXT,
    category_middle TEXT,
    mf_memo         TEXT,
    is_transfer     INTEGER NOT NULL DEFAULT 0,
    is_target       INTEGER NOT NULL DEFAULT 1,
    reason_memo     TEXT,
    first_seen_at   TEXT NOT NULL,
    updated_at      TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS expense_items (
    expense_id TEXT NOT NULL REFERENCES expenses(id),
    item_note  TEXT NOT NULL,
    PRIMARY KEY (expense_id, item_note)
);
CREATE TABLE IF NOT EXISTS fetch_log (
    run_at  TEXT NOT NULL,
    status  TEXT NOT NULL,
    rows    INTEGER,
    message TEXT
);
"""

# reason_memo はユーザー入力なので再取得で上書きしない
UPSERT = """
INSERT INTO expenses (id, date, content, amount, institution, category_large,
    category_middle, mf_memo, is_transfer, is_target, first_seen_at, updated_at)
VALUES (:id, :date, :content, :amount, :institution, :category_large,
    :category_middle, :mf_memo, :is_transfer, :is_target, :now, :now)
ON CONFLICT(id) DO UPDATE SET
    date = excluded.date,
    content = excluded.content,
    amount = excluded.amount,
    institution = excluded.institution,
    category_large = excluded.category_large,
    category_middle = excluded.category_middle,
    mf_memo = excluded.mf_memo,
    is_transfer = excluded.is_transfer,
    is_target = excluded.is_target,
    updated_at = excluded.updated_at
"""


def connect(path: Path) -> sqlite3.Connection:
    conn = sqlite3.connect(path)
    conn.executescript(SCHEMA)
    return conn


def upsert_expenses(conn: sqlite3.Connection, rows: list[dict]) -> int:
    """Insert or update expenses; returns the number of rows that were new."""
    now = datetime.now().isoformat(timespec="seconds")
    before = conn.execute("SELECT COUNT(*) FROM expenses").fetchone()[0]
    with conn:
        conn.executemany(UPSERT, [{**r, "now": now} for r in rows])
    after = conn.execute("SELECT COUNT(*) FROM expenses").fetchone()[0]
    return after - before


def log_fetch(conn: sqlite3.Connection, status: str, rows: int | None, message: str = "") -> None:
    with conn:
        conn.execute(
            "INSERT INTO fetch_log VALUES (?, ?, ?, ?)",
            (datetime.now().isoformat(timespec="seconds"), status, rows, message),
        )


def consecutive_failures(conn: sqlite3.Connection) -> int:
    count = 0
    for (status,) in conn.execute("SELECT status FROM fetch_log ORDER BY run_at DESC, rowid DESC"):
        if status == "ok":
            break
        count += 1
    return count
