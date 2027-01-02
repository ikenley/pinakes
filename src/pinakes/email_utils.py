"""MIME parsing and reply construction helpers."""

import html
import re
from email import message_from_bytes, policy
from email.message import EmailMessage

import boto3


def send_email(
    ses: boto3.client,
    from_address: str,
    to_address: str,
    subject: str,
    message_text: str,
):
    """Build an email response"""
    email = EmailMessage()
    email["From"] = from_address
    email["To"] = to_address
    email["Subject"] = subject
    email.set_content(message_text)
    ses.send_raw_email(RawMessage={"Data": email.as_bytes()})
    return email
