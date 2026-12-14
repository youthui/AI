import hashlib
import re

from bs4 import BeautifulSoup

DATE_RE = re.compile(r"(\d{1,2})/(\d{1,2})")
AMOUNT_RE = re.compile(r"-?[\d,]+")


def _text(row, selector: str) -> str:
    if not selector:
        return ""
    el = row.select_one(selector)
    return el.get_text(" ", strip=True) if el else ""


def _input_value(row, selector: str) -> str | None:
    if not selector:
        return None
    el = row.select_one(selector)
    return el.get("value") if el else None


def parse_amount(text: str) -> int | None:
    m = AMOUNT_RE.search(text.replace("−", "-").replace(" ", ""))
    return int(m.group().replace(",", "")) if m else None


def parse_date(text: str, year: int, month: int) -> str | None:
    """MF shows 'MM/DD(曜)' without a year; infer it from the page's month."""
    m = DATE_RE.search(text)
    if not m:
        return None
    mm, dd = int(m.group(1)), int(m.group(2))
    y = year - 1 if mm > month else year  # 1月ページに12月分が混ざる場合
    return f"{y:04d}-{mm:02d}-{dd:02d}"


def fallback_id(row: dict) -> str:
    key = "|".join(str(row[k]) for k in ("date", "content", "amount", "institution"))
    return "h_" + hashlib.sha1(key.encode()).hexdigest()[:16]


def parse_cf_page(html: str, selectors: dict, year: int, month: int) -> tuple[list[dict], list[str]]:
    """Returns (expenses, warnings). Rows that cannot be parsed go to warnings."""
    soup = BeautifulSoup(html, "html.parser")
    expenses, warnings = [], []
    for i, tr in enumerate(soup.select(selectors["row"])):
        date = parse_date(_text(tr, selectors["date"]), year, month)
        amount = parse_amount(_text(tr, selectors["amount"]))
        if date is None or amount is None:
            warnings.append(f"row {i}: 日付または金額を解析できない")
            continue
        large = _text(tr, selectors["category_large"])
        target = _input_value(tr, selectors.get("target_input", ""))
        row = {
            "date": date,
            "content": _text(tr, selectors["content"]),
            "amount": amount,
            "institution": _text(tr, selectors["institution"]),
            "category_large": large,
            "category_middle": _text(tr, selectors["category_middle"]),
            "mf_memo": _text(tr, selectors["memo"]),
            # 振替の判定方法は未検証。実ページ確認後に見直す
            "is_transfer": int("振替" in large),
            "is_target": 0 if target == "0" else 1,
        }
        row["id"] = _input_value(tr, selectors.get("id_input", "")) or fallback_id(row)
        expenses.append(row)
    return expenses, warnings


def parse_month_total(html: str, selector: str) -> int | None:
    if not selector:
        return None
    el = BeautifulSoup(html, "html.parser").select_one(selector)
    return parse_amount(el.get_text()) if el else None
