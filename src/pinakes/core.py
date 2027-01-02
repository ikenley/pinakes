"""Core business logic"""

from dataclasses import dataclass
import logging
from typing import Any

import boto3
from pinakes.config import Config
from pinakes.agent import run_agent
from pinakes.email_utils import send_email

logger = logging.getLogger()


@dataclass(frozen=True)
class ResearchResult:
    """Result of the research task."""

    summary: str
    sources: list[str]


@dataclass(frozen=True)
class JobSummary:
    """Summary report on outcome of the core business logic."""

    status: str
    message: str


def run(
    config: Config,
    ses: boto3.client,
    topic_id: str,
    topic_name: str,
    subscriber_emails: list[str],
) -> JobSummary:
    """Run the core business logic of the application."""
    logger.info(
        f"Running core logic for topic '{topic_name}' with subscribers: {subscriber_emails}"
    )
    # Get previous summaries from DynamoDB
    # Get summary from agent
    agent_response = run_agent(
        prompt=f"Search for the news about the Boston Red Sox from the past week and summarize it in a few sentences. Include sources.",
        api_key=config.openrouter_api_key,
        model_id=config.model_id,
        exa_api_key=config.exa_api_key,
    )
    # Store summary and sources in DynamoDB
    # Send summary to subscribers via SES
    for email in subscriber_emails:
        send_email(
            ses=ses,
            from_address=config.from_email_address,
            to_address=email,
            subject=f"Weekly Summary: {topic_name}",
            message_text=agent_response,
        )

    # Placeholder for core logic implementation
    return JobSummary(status="success", message=agent_response)
