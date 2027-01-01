# handler.py
from dataclasses import asdict
import os
import boto3
from pinakes.config import Config
from pinakes.core import run

# Module scope: runs once per cold start, reused on warm invocations
ssm = boto3.client("ssm")
config_ssm_param_name = os.environ["CONFIG_SSM_PARAM_NAME"]
config = Config.from_ssm(ssm, config_ssm_param_name)


def handler(event, context):
    report = run(config)
    return asdict(report)
