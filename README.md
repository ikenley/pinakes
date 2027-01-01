# pinakes

An agentic research assistant that compiles news and indexes it over time.

## Getting Started

1. Install [astral (uv)](https://docs.astral.sh/uv/)
2. `uv sync`
3. Configure environment values: `cp .env.example .env`
4. Local development: `uv run start`

## Environment

`OPENROUTER_API_KEY`: See [openrouter](https://openrouter.ai/docs/quickstart).

`MODEL_ID` (optional): An [OpenRouter model ID](https://openrouter.ai/models).

`EXA_API_KEY`: See [Exa](https://exa.ai/docs/get-started/quickstart). Used to search the web through the [Exa MCP server](https://exa.ai/docs/reference/exa-mcp).

## Structure

iac: Stores Terraform scripts to manage the AWS hosting infrastructure
scripts: Ad hoc scripts for things such as deployment
src: The source code
tests: `pytest` tests

## Hosting



## Terraform + AWS Cloud Hosting

This project uses Terraform to manage the AWS cloud infrastructure. 

The basic structure is:
Event Bridge Scheduled Event > Lambda, Strands, OpenRouter > DyanamoDB > SES
1. An EventBridge Scheduler triggers a Lambda Function on a CRON cadence
2. The Lambda runs the Strands SDK with OpenRouter for inference. It uses [Exa](https://exa.ai/) to search about a given topic and summarize recent news.
3. DynamoDB stores a log of the summaries and sources.
4. SES sends an email summary of updates.

To make updates:
```
cd iac/projects/dev
terraform init
terraform apply
```

## Why Pinakes?

[Pinakes](https://en.wikipedia.org/wiki/Pinakes) is
> The Pinakes (Ancient Greek: Πίνακες 'tables', plural of πίναξ pinax) is a lost bibliographic work composed by Callimachus (310/305–240 BCE) that is popularly considered to be the first library catalog in the West; its contents were based upon the holdings of the Library of Alexandria during Callimachus's tenure there during the third century BCE.

My hope is that this will allow people (primarily myself, to be honest) to gather, index, and accumulate knowledge.