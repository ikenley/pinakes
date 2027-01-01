"""Core business logic"""

from dataclasses import dataclass
from typing import Any
from pinakes.config import Config
from pinakes.agent import run_agent


@dataclass(frozen=True)
class ResearchParams:
    """Parameters for the research task."""

    topic: str
    subscriber_emails: list[str]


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


def run(config: Config):
    """Run the core business logic of the application."""
    # Params: topic, subscriber_emails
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

    # Placeholder for core logic implementation
    print("Running core business logic...")
    return JobSummary(status="success", message=agent_response)
