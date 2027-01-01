"""Sensitive runtime config, read from either:
- an SSM SecureString parameter (for Lamdas)
- Environment variables (for local development and Docker containers)
"""

import os
from dataclasses import dataclass
from functools import cache
import json
import boto3
from dotenv import find_dotenv, load_dotenv


@dataclass(frozen=True)
class Config:
    openrouter_api_key: str
    model_id: str = os.environ.get("MODEL_ID", "anthropic/claude-opus-5.5")

    @classmethod
    def from_env(cls) -> "Config":
        load_dotenv()
        return cls(openrouter_api_key=os.environ["OPENROUTER_API_KEY"])

    @classmethod
    @cache
    def from_ssm(cls, ssm: boto3.client, config_ssm_param_name: str) -> "Config":
        """Return the decrypted config, fetched once per execution environment.

        Warm invocations reuse the cached value; a container recycle picks up a
        rotated secret.
        """
        response = ssm.get_parameter(Name=config_ssm_param_name, WithDecryption=True)
        config_dict = json.loads(response["Parameter"]["Value"])
        return cls(**config_dict)
