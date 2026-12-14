from dataclasses import dataclass
from datetime import date, datetime
from pathlib import Path

from playwright.sync_api import sync_playwright

from .config import Config


class LoginExpired(Exception):
    pass


@dataclass
class Snapshot:
    year: int
    month: int
    html_path: Path
    png_path: Path


def _shift_month(year: int, month: int, delta: int) -> tuple[int, int]:
    total = year * 12 + (month - 1) + delta
    return total // 12, total % 12 + 1


def login(cfg: Config) -> None:
    """Open a visible browser so the user can log in by hand; the session stays in the profile."""
    with sync_playwright() as p:
        ctx = p.chromium.launch_persistent_context(cfg.profile_dir, headless=False)
        page = ctx.new_page()
        page.goto(cfg.mf["cf_url"])
        input("ブラウザで MF にログインし、家計簿ページが表示されたら Enter を押してください: ")
        ctx.close()


def fetch(cfg: Config, today: date | None = None) -> list[Snapshot]:
    """Save HTML and a screenshot for the current month and `months_back` earlier months."""
    today = today or date.today()
    stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    snapshots = []
    with sync_playwright() as p:
        ctx = p.chromium.launch_persistent_context(cfg.profile_dir, headless=cfg.mf.get("headless", True))
        try:
            page = ctx.new_page()
            page.goto(cfg.mf["cf_url"], wait_until="networkidle")
            if cfg.mf["login_host"] in page.url:
                raise LoginExpired(page.url)
            year, month = today.year, today.month
            for i in range(cfg.mf.get("months_back", 1) + 1):
                if i > 0:
                    page.click(cfg.selectors["prev_month_button"])
                    page.wait_for_load_state("networkidle")
                    year, month = _shift_month(year, month, -1)
                base = cfg.snapshot_dir / f"{stamp}_{year:04d}{month:02d}"
                html_path, png_path = base.with_suffix(".html"), base.with_suffix(".png")
                html_path.write_text(page.content(), encoding="utf-8")
                page.screenshot(path=png_path, full_page=True)
                snapshots.append(Snapshot(year, month, html_path, png_path))
        finally:
            ctx.close()
    return snapshots
