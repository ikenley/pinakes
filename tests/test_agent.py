from unittest.mock import MagicMock

from pinakes import agent, core
from pinakes.config import Config


def test_run_agent_uses_exa_mcp_tools(monkeypatch):
    client_cls, agent_cls = MagicMock(), MagicMock()
    monkeypatch.setattr(agent, "MCPClient", client_cls)
    monkeypatch.setattr(agent, "Agent", agent_cls)
    agent_cls.return_value.return_value = "summary"

    result = agent.run_agent("prompt", "router-key", "model", "exa-key")

    assert result == "summary"
    client_cls.assert_called_once_with(
        url=agent.EXA_MCP_URL, headers={"x-api-key": "exa-key"}
    )
    exa = client_cls.return_value.__enter__.return_value
    assert agent_cls.call_args.kwargs["tools"] is exa.list_tools_sync.return_value
    agent_cls.return_value.assert_called_once_with("prompt")


def test_core_passes_config_to_agent(monkeypatch):
    run_agent = MagicMock(return_value="summary")
    monkeypatch.setattr(core, "run_agent", run_agent)

    core.run(Config(openrouter_api_key="router-key", exa_api_key="exa-key", model_id="m"))

    kwargs = run_agent.call_args.kwargs
    assert kwargs["api_key"] == "router-key"
    assert kwargs["exa_api_key"] == "exa-key"
    assert kwargs["model_id"] == "m"


def test_from_env_reads_keys_and_model(monkeypatch):
    monkeypatch.setattr("pinakes.config.load_dotenv", lambda: None)
    monkeypatch.setenv("OPENROUTER_API_KEY", "router-key")
    monkeypatch.setenv("EXA_API_KEY", "exa-key")
    monkeypatch.setenv("MODEL_ID", "some/model")

    assert Config.from_env() == Config("router-key", "exa-key", "some/model")
