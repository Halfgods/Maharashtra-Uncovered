"""Rejection email for failed contributions (SMTP, stdlib only).

Configured via .env: SMTP_USERNAME / SMTP_PASSWORD (Gmail app password works
with smtp.gmail.com:587), optional SMTP_HOST / SMTP_PORT / SMTP_FROM.
Returns a short status string: "sent" | "not_configured" | "failed: ...".
"""
import smtplib
from email.message import EmailMessage

from .config import settings


def send_rejection_email(to_email: str, contributor_name: str, site_name: str,
                         failed_checks: list[str]) -> str:
    if not settings.smtp_username or not settings.smtp_password or not to_email:
        return "not_configured"
    reasons = ", ".join(failed_checks) if failed_checks else "verification"
    msg = EmailMessage()
    msg["Subject"] = f"Your contribution to {site_name} was rejected"
    msg["From"] = settings.smtp_from
    msg["To"] = to_email
    msg.set_content(
        f"Hi {contributor_name},\n\n"
        f"Thank you for contributing to {site_name} on Maharashtra Heritage Sites.\n"
        f"We are sorry, but your contribution was rejected. Reason(s): {reasons}.\n\n"
        "Please try again with a clear (non-blurry) photo of the same place, "
        "a respectful experience note in 5-10 lines, and no abusive words.\n\n"
        "— Maharashtra Heritage Sites team"
    )
    try:
        with smtplib.SMTP(settings.smtp_host, settings.smtp_port, timeout=30) as s:
            s.starttls()
            s.login(settings.smtp_username, settings.smtp_password)
            s.send_message(msg)
        return "sent"
    except Exception as e:
        return f"failed: {type(e).__name__}"
