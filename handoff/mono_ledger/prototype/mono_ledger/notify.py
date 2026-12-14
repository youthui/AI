import os
import smtplib
from datetime import datetime
from email.message import EmailMessage
from pathlib import Path


def send_mail(mail_cfg: dict, subject: str, body: str) -> bool:
    """Important events. Returns False when mail is disabled or fails."""
    if not mail_cfg.get("enabled"):
        print(f"[mail disabled] {subject}\n{body}")
        return False
    msg = EmailMessage()
    msg["Subject"] = f"[mono_ledger] {subject}"
    msg["From"] = mail_cfg["user"]
    msg["To"] = mail_cfg["to"]
    msg.set_content(body)
    password = os.environ.get(mail_cfg["app_password_env"], "")
    try:
        with smtplib.SMTP_SSL(mail_cfg["smtp_host"], mail_cfg["smtp_port"]) as s:
            s.login(mail_cfg["user"], password)
            s.send_message(msg)
        return True
    except (OSError, smtplib.SMTPException) as e:
        print(f"[mail failed] {e}")
        return False


def add_maintenance_task(data_dir: Path, title: str, body: str) -> None:
    """Non-urgent events. Kept in a local file until the kanban board is decided."""
    path = data_dir / "maintenance_tasks.md"
    with open(path, "a", encoding="utf-8") as f:
        f.write(f"- [ ] {datetime.now():%Y-%m-%d %H:%M} {title}\n")
        for line in body.splitlines():
            f.write(f"    {line}\n")
