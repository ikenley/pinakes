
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
