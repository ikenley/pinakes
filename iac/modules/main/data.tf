locals {
  core_output_prefix = "/${var.namespace}/${var.env}/core"
}

# Network
locals {
  private_subnets = split(",", data.aws_ssm_parameter.private_subnets.value)
}

data "aws_ssm_parameter" "vpc_id" {
  name = "${local.core_output_prefix}/vpc_id"
}

data "aws_ssm_parameter" "private_subnets" {
  name = "${local.core_output_prefix}/private_subnets"
}

# CI/CD
data "aws_ssm_parameter" "codestar_connection_arn" {
  name = "${local.core_output_prefix}/codestar_connection_arn"
}

# Get placeholder ECR image to bootstrap the Lambda function 
# This is a workaround to prevent the circular dependency with the CI/CD pipeline
data "aws_ecr_repository" "placeholder" {
  name = "ik-dev-storybook-lambda"
}
data "aws_ecr_images" "placeholder" {
  repository_name = "ik-dev-storybook-lambda"
}
locals {
  placeholder_image_uri = "${data.aws_ecr_repository.placeholder.repository_url}:${data.aws_ecr_images.placeholder.image_ids[0].image_tag}"
}
