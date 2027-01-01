"""Strands agent wrapper around OpenRouter with AgentCore Memory."""

import os
from functools import cache

from strands import Agent
from strands.models.openai import OpenAIModel

from pinakes.config import Config

OPENROUTER_BASE_URL = "https://openrouter.ai/api/v1"

SYSTEM_PROMPT = (
    "You are a helpful assistant that chats over email. "
    "Reply in plain text suitable for an email body: no markdown formatting "
    "unless the user asks for code. Be concise and friendly. "
    "You may have memory of earlier messages in this thread and of past "
    "conversations with this sender; use it naturally when relevant."
)


@cache
def _get_model(api_key: str, model_id: str) -> OpenAIModel:
    """Build the model once per execution environment so warm invocations
    reuse the underlying HTTP client and its connection pool."""
    return OpenAIModel(
        client_args={
            "api_key": api_key,
            "base_url": OPENROUTER_BASE_URL,
        },
        model_id=model_id,
        params={"max_tokens": 16384},
    )


def run_agent(prompt: str, api_key: str, model_id: str) -> str:
    agent = Agent(
        model=_get_model(api_key, model_id),
        system_prompt=SYSTEM_PROMPT,
        callback_handler=None,
    )
    result = agent(prompt)
    return str(result)
