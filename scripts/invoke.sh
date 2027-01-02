# Invoke the Lambda function
aws lambda invoke response.json \
    --function-name ik-dev-pinakes-lambda \
    --cli-binary-format raw-in-base64-out \
    --payload '{ "topic_id" : "boston-redsox" }'
