import os

from pinakes.core import run
from pinakes.config import Config
import boto3
from dotenv import load_dotenv


def main():
    """Local entry point"""
    load_dotenv()
    config = Config.from_env()
    report = run(
        config=config,
        ses=boto3.client("ses"),
        topic_id="boston-redsox",
        topic_name="Boston Red Sox",
        subscriber_emails=[os.environ.get("TO_EMAIL_ADDRESS")],
    )
    print(f"Report: {report.status} - {report.message}")
