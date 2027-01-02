# handler.py
from dataclasses import asdict
from pinakes.config import Config
from pinakes.core import run

# Module scope: runs once per cold start, reused on warm invocations
config = Config.from_env()


def handler(event, context):
    report = run(config)
    return asdict(report)
