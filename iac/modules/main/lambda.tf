#-------------------------------------------------------------------------------
# Lambda Function which handles the inbound email -> agent -> reply loop.
#-------------------------------------------------------------------------------

locals {
  research_agent_id = "${local.id}-lambda"
}

resource "aws_lambda_function" "research_agent" {
  function_name = local.research_agent_id
  description   = "${local.research_agent_id} inbound email AI agent"
  role          = aws_iam_role.research_agent.arn

  # Placeholder image uri; the real image is pushed by src/build_and_push.sh
  image_uri    = "924586450630.dkr.ecr.us-east-1.amazonaws.com/ik-dev-storybook-lambda:20260226"
  package_type = "Image"

  timeout     = 300 # 5 minutes
  memory_size = 1024

  environment {
    variables = {
      OPENROUTER_API_KEY = var.openrouter_api_key
      MODEL_ID           = var.model_id
      EXA_API_KEY        = var.exa_api_key
    }
  }

  vpc_config {
    subnet_ids         = local.private_subnets
    security_group_ids = [aws_security_group.research_agent.id]
  }

  lifecycle {
    ignore_changes = [
      image_uri
    ]
  }

  tags = local.tags
}

# SES invokes the Lambda asynchronously; without this, a failure after the
# Bedrock call would retry the whole email and could send duplicate replies.
resource "aws_lambda_function_event_invoke_config" "research_agent" {
  function_name          = aws_lambda_function.research_agent.function_name
  maximum_retry_attempts = 0
}

resource "aws_iam_role" "research_agent" {
  name = local.research_agent_id

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      },
    ]
  })

  tags = local.tags
}

resource "aws_iam_role_policy_attachment" "research_agent" {
  role       = aws_iam_role.research_agent.name
  policy_arn = aws_iam_policy.research_agent.arn
}

resource "aws_iam_policy" "research_agent" {
  name        = local.research_agent_id
  path        = "/"
  description = "Lambda execution policy for ${local.research_agent_id}"

  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "AllowLogging",
        "Effect" : "Allow",
        "Action" : [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        "Resource" : "*"
      },
      {
        "Sid" : "AllowVpcAccess",
        "Effect" : "Allow",
        "Action" : [
          "ec2:CreateNetworkInterface",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DeleteNetworkInterface"
        ],
        "Resource" : "*"
      },
      # {
      #   "Sid" : "AllowSendEmail",
      #   "Effect" : "Allow",
      #   "Action" : [
      #     "ses:SendEmail",
      #     "ses:SendRawEmail"
      #   ],
      #   "Resource" : aws_ses_domain_identity.inbound.arn
      # },
      # {
      #   "Sid" : "GetSSMParams",
      #   "Effect" : "Allow",
      #   "Action" : [
      #     "ssm:GetParameter"
      #   ],
      #   "Resource" : aws_ssm_parameter.lambda_config.arn
      # },
      # {
      #   # Required to read the SecureString above; scoped so the key can only
      #   # be used through SSM.
      #   "Sid" : "DecryptSSMParams",
      #   "Effect" : "Allow",
      #   "Action" : [
      #     "kms:Decrypt"
      #   ],
      #   "Resource" : "*",
      #   "Condition" : {
      #     "StringEquals" : {
      #       "kms:ViaService" : "ssm.${local.aws_region}.amazonaws.com"
      #     }
      #   }
      # },
    ]
  })
}

#------------------------------------------------------------------------------
# Lambda security group
#------------------------------------------------------------------------------

resource "aws_security_group" "research_agent" {
  name        = "${local.research_agent_id}-sg"
  description = "${local.research_agent_id} security group"
  vpc_id      = data.aws_ssm_parameter.vpc_id.value
}

resource "aws_security_group_rule" "research_agent_egress_https" {
  security_group_id = aws_security_group.research_agent.id
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
}


#------------------------------------------------------------------------------
# Lambda config SSM parameter for sensitive values
#------------------------------------------------------------------------------
resource "aws_ssm_parameter" "lambda_config" {
  name      = "${local.output_prefix}/lambda_config"
  type      = "SecureString"
  overwrite = true
  value = jsonencode({
    "OPENROUTER_API_KEY" : "TODO"
  })

  lifecycle {
    ignore_changes = [value]
  }
}
