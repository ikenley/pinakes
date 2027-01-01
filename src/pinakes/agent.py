"""Strands agent wrapper around OpenRouter with AgentCore Memory."""

from datetime import datetime, timezone
from functools import cache

from strands import Agent
from strands.models.openai import OpenAIModel
from strands.tools.mcp import MCPClient

OPENROUTER_BASE_URL = "https://openrouter.ai/api/v1"

# Naming tools replaces Exa's defaults, which include billable agent runs.
# The advanced search tool is the one that supports published-date filters.
EXA_MCP_URL = "https://mcp.exa.ai/mcp?tools=web_search_advanced_exa,web_fetch_exa"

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


def run_agent(prompt: str, api_key: str, model_id: str, exa_api_key: str) -> str:
    today = datetime.now(timezone.utc).date().isoformat()
    # Connect per run so warm Lambda invocations never reuse a stale session.
    with MCPClient(url=EXA_MCP_URL, headers={"x-api-key": exa_api_key}) as exa:
        agent = Agent(
            model=_get_model(api_key, model_id),
            system_prompt=f"{SYSTEM_PROMPT} Today's date is {today} (UTC).",
            callback_handler=None,
            tools=exa.list_tools_sync(),
        )
        return str(agent(prompt))
