# handler.py
from dataclasses import asdict
import logging

import boto3
from pinakes.config import Config
from pinakes.core import run

logger = logging.getLogger()

# Module scope: runs once per cold start, reused on warm invocations
config = Config.from_env()


def handler(event, context):
    topic_id = event.get("topic_id", "boston-redsox")
    topic_name = event.get("topic_name", "Boston Red Sox")
    subscriber_email_csv = event.get("subscriber_emails", "")

    logger.info(f"""\
        topic_id: {topic_id}, 
        topic_name: {topic_name}, 
        subscriber_emails: {subscriber_email_csv}""")

    subscriber_emails = [
        email.strip() for email in subscriber_email_csv.split(",") if email.strip()
    ]

    report = run(
        config=config,
        ses=boto3.client("ses"),
        topic_id=topic_id,
        topic_name=topic_name,
        subscriber_emails=subscriber_emails,
    )
    return asdict(report)
