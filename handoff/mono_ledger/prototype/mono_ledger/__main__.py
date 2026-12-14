import argparse
import sys
from pathlib import Path

from . import db, notify, parser
from .config import Config, load


def ingest(cfg: Config, conn, html: str, year: int, month: int, source: str) -> tuple[int, int]:
    """Parse one page into the DB. Returns (parsed rows, new rows)."""
    rows, warnings = parser.parse_cf_page(html, cfg.selectors, year, month)
    new = db.upsert_expenses(conn, rows)
    if warnings:
        notify.add_maintenance_task(
            cfg.data_dir, f"HTML 解析で {len(warnings)} 行を読めなかった ({year}/{month:02d})",
            f"source: {source}\n" + "\n".join(warnings),
        )
    page_total = parser.parse_month_total(html, cfg.selectors.get("month_total", ""))
    if page_total is not None:
        parsed_total = sum(r["amount"] for r in rows if r["is_target"] and not r["is_transfer"])
        if parsed_total != page_total:
            notify.send_mail(
                cfg.mail, f"月合計が一致しない ({year}/{month:02d})",
                f"画面: {page_total}\n解析: {parsed_total}\nsource: {source}",
            )
    return len(rows), new


def cmd_fetch(cfg: Config) -> int:
    from .fetcher import LoginExpired, fetch

    conn = db.connect(cfg.db_path)
    try:
        snapshots = fetch(cfg)
    except LoginExpired as e:
        db.log_fetch(conn, "login_expired", None, str(e))
        notify.send_mail(cfg.mail, "MF のログインが切れています",
                         "login コマンドで再ログインしてください。")
        return 1
    except Exception as e:  # 取得失敗は種類を問わず記録して通知判定に回す
        db.log_fetch(conn, "error", None, repr(e))
        if db.consecutive_failures(conn) >= 2:
            notify.send_mail(cfg.mail, "取得が2回連続で失敗", repr(e))
        return 1
    total_rows = total_new = 0
    for s in snapshots:
        rows, new = ingest(cfg, conn, s.html_path.read_text(encoding="utf-8"), s.year, s.month, str(s.html_path))
        total_rows += rows
        total_new += new
    db.log_fetch(conn, "ok", total_rows, f"new={total_new}")
    print(f"取得 {total_rows} 件（新規 {total_new} 件）")
    return 0


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(prog="mono_ledger")
    ap.add_argument("--config", type=Path, default=Path("config.toml"))
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("login", help="ブラウザを開いて手動ログイン")
    sub.add_parser("fetch", help="MF から取得して DB に保存")
    imp = sub.add_parser("import-html", help="保存済み HTML を DB に取り込む")
    imp.add_argument("html", type=Path)
    imp.add_argument("--year", type=int, required=True)
    imp.add_argument("--month", type=int, required=True)
    args = ap.parse_args(argv)

    cfg = load(args.config)
    if args.cmd == "login":
        from .fetcher import login
        login(cfg)
        return 0
    if args.cmd == "fetch":
        return cmd_fetch(cfg)
    conn = db.connect(cfg.db_path)
    rows, new = ingest(cfg, conn, args.html.read_text(encoding="utf-8"), args.year, args.month, str(args.html))
    print(f"解析 {rows} 件（新規 {new} 件）")
    return 0


if __name__ == "__main__":
    sys.exit(main())
