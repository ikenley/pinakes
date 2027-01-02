variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

variable "namespace" {
  description = "Project namespace to use as a base for most resources"
}

variable "env" {
  description = "Environment used for tagging images etc."
}

variable "is_prod" {
  description = ""
  type        = bool
}

# CodeBuild

variable "source_repository_url" {
  description = "HTTPS clone URL of the GitHub repository"
  type        = string
}

variable "git_branch" {
  description = "Git branch to build"
  type        = string
  default     = "main"
}

# Agent Lambda

variable "openrouter_api_key" {
  description = "OpenRouter API key used by the Strands agent"
  type        = string
}

variable "model_id" {
  description = "OpenRouter model id used by the Strands agent"
  type        = string
  default     = "anthropic/claude-opus-5.6"
}

variable "exa_api_key" {
  description = "EXA API key used by the Strands agent"
  type        = string
}

variable "ses_email_domain" {
  description = "SES verified domain used for sending emails"
  type        = string
}

variable "subscriber_emails_csv" {
  description = "Comma-separated list of subscriber emails for the research agent"
  type        = string
}
