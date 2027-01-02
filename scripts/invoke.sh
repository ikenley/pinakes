#!/usr/bin/env bash
# Invoke the Lambda function. Reads TO_EMAIL_ADDRESS from the gitignored .env.
set -euo pipefail

cd "$(dirname "$0")/.."

set -a
source .env
set +a

payload="$(jq -n --arg emails "${TO_EMAIL_ADDRESS:?Set TO_EMAIL_ADDRESS in .env}" '{
    topic_id: "boston-redsox",
    topic_name: "Boston Red Sox",
    subscriber_emails: $emails
}')"

aws lambda invoke response.json \
    --function-name ik-dev-pinakes-lambda \
    --cli-binary-format raw-in-base64-out \
    --payload "$payload"
