from pinakes.core import run
from pinakes.config import Config
from dotenv import load_dotenv


def main():
    """Local entry point"""
    load_dotenv()
    config = Config.from_env()
    report = run(config)
    print(f"Report: {report.status} - {report.message}")
