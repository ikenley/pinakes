#-------------------------------------------------------------------------------
# Use EventBridge schedule to trigger the research agent Lambda function weekly
#-------------------------------------------------------------------------------

resource "aws_scheduler_schedule_group" "research_agent" {
  name = local.id

  tags = local.tags
}

resource "aws_scheduler_schedule" "research_agent" {
  name       = "${local.id}-weekly"
  group_name = aws_scheduler_schedule_group.research_agent.name

  flexible_time_window {
    mode                      = "FLEXIBLE"
    maximum_window_in_minutes = 60
  }

  schedule_expression = "cron(15 5 ? * FRI *)" # Every Friday at 5:15 AM UTC

  target {
    arn = aws_lambda_function.research_agent.arn
    input = jsonencode({
      "topic_id" : "boston-redsox",
      "topic_name" : "Boston Red Sox",
      "subscriber_emails" : var.subscriber_emails_csv
    })
    role_arn = aws_iam_role.research_agent_scheduler.arn
  }
}


resource "aws_iam_role" "research_agent_scheduler" {
  name = "${local.id}-scheduler"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "scheduler.amazonaws.com" }
      Condition = {
        StringEquals = { "aws:SourceAccount" = local.account_id }
        ArnLike      = { "aws:SourceArn" = aws_scheduler_schedule_group.research_agent.arn }
      }
    }]
  })

  tags = local.tags
}

resource "aws_iam_role_policy" "research_agent_scheduler" {
  name = "${local.id}-scheduler"
  role = aws_iam_role.research_agent_scheduler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "InvokeRevisitPrediction"
        Effect   = "Allow"
        Action   = ["lambda:InvokeFunction"]
        Resource = [aws_lambda_function.research_agent.arn]
      },
      {
        Sid      = "DeadLetter"
        Effect   = "Allow"
        Action   = ["sqs:SendMessage"]
        Resource = [aws_sqs_queue.research_agent_dlq.arn]
      },
    ]
  })
}

# Reminders that were never sent. Scheduler writes here if it can't invoke the
# Lambda, and the Lambda's failure destination does if every attempt throws.
resource "aws_sqs_queue" "research_agent_dlq" {
  name = "${local.id}-dlq"

  sqs_managed_sse_enabled = true

  # 14 days, the SQS maximum
  message_retention_seconds = 1209600

  tags = local.tags
}
