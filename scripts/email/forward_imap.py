#!/usr/bin/env python3
"""
Lightweight IMAP forwarder for Hostinger mailboxes.
Reads unseen messages from INBOX and forwards to FORWARD_TO list via SMTP.

Env vars:
  IMAP_HOST=imap.hostinger.com
  IMAP_USER=usuario@tu-dominio.com
  IMAP_PASS=********
  SMTP_HOST=smtp.hostinger.com
  SMTP_PORT=465
  SMTP_USER=usuario@tu-dominio.com (optional; defaults to IMAP_USER)
  SMTP_PASS=******** (optional; defaults to IMAP_PASS)
  FORWARD_TO=a@destino.com,b@destino.com
"""
import os, imaplib, email, smtplib, ssl

IMAP_HOST=os.getenv("IMAP_HOST","imap.hostinger.com")
IMAP_USER=os.getenv("IMAP_USER")
IMAP_PASS=os.getenv("IMAP_PASS")
SMTP_HOST=os.getenv("SMTP_HOST","smtp.hostinger.com")
SMTP_PORT=int(os.getenv("SMTP_PORT","465"))
SMTP_USER=os.getenv("SMTP_USER", IMAP_USER)
SMTP_PASS=os.getenv("SMTP_PASS", IMAP_PASS)
FORWARD_TO=[x.strip() for x in os.getenv("FORWARD_TO","" ).split(",") if x.strip()]

def main():
    assert IMAP_USER and IMAP_PASS, "IMAP_USER/IMAP_PASS required"
    assert FORWARD_TO, "FORWARD_TO comma-separated list required"
    m = imaplib.IMAP4_SSL(IMAP_HOST)
    m.login(IMAP_USER, IMAP_PASS)
    m.select("INBOX")
    typ, data = m.search(None, '(UNSEEN)')
    ids = data[0].split()
    if not ids:
        m.logout(); return
    context = ssl.create_default_context()
    with smtplib.SMTP_SSL(SMTP_HOST, SMTP_PORT, context=context) as s:
        s.login(SMTP_USER, SMTP_PASS)
        for i in ids:
            typ, msg_data = m.fetch(i, '(RFC822)')
            raw = msg_data[0][1]
            msg = email.message_from_bytes(raw)
            msg.add_header("X-Forwarded-By","Ignacio/Hostinger VPS")
            for rcpt in FORWARD_TO:
                s.sendmail(IMAP_USER, rcpt, msg.as_string())
    m.logout()

if __name__ == "__main__":
    main()

