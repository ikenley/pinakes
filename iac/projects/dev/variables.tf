
variable "openrouter_api_key" {
  description = "OpenRouter API key used by the Strands agent"
  type        = string
  sensitive   = true
}

variable "exa_api_key" {
  description = "EXA API key used by the Strands agent"
  type        = string
  sensitive   = true
}

variable "subscriber_emails_csv" {
  description = "Comma-separated list of subscriber emails for the research agent"
  type        = string
}
