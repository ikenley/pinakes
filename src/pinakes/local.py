from pinakes.core import run
from pinakes.config import Config


def main():
    """Local entry point"""
    config = Config.from_env()
    report = run(config)
    print(f"Report: {report.status} - {report.message}")
