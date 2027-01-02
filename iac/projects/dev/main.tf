# ------------------------------------------------------------------------------
# pinakes
# Inbound email AI chat agent
# ------------------------------------------------------------------------------

terraform {
  required_version = ">= 0.14"

  backend "s3" {
    profile = "terraform-dev"
    region  = "us-east-1"
    bucket  = "924586450630-terraform-state"
    key     = "pinakes/dev/terraform.tfstate.json"
  }
}

provider "aws" {
  region  = "us-east-1"
  profile = "terraform-dev"
}

# ------------------------------------------------------------------------------
# Resources
# ------------------------------------------------------------------------------

module "main" {
  source = "../../modules/main"

  namespace = "ik"
  env       = "dev"
  is_prod   = false

  source_repository_url = "https://github.com/ikenley/pinakes.git"
  git_branch            = "terraform" # TODO revert to "main"

  openrouter_api_key = var.openrouter_api_key
  model_id           = "anthropic/claude-sonnet-5.6"
  exa_api_key        = var.exa_api_key

  ses_email_domain      = "ikenley.com"
  subscriber_emails_csv = var.subscriber_emails_csv
}
