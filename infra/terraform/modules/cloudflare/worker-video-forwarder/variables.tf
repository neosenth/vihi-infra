variable "account_id" {
  description = "Cloudflare account id"
  type        = string
}

variable "script_name" {
  description = "Cloudflare Worker script name"
  type        = string
}

variable "lambda_url" {
  description = "HTTPS endpoint to invoke Lambda orchestrator"
  type        = string
}

variable "bearer_token" {
  description = "Shared bearer token used in Worker -> Lambda request"
  type        = string
  sensitive   = true
}

variable "compatibility_date" {
  description = "Cloudflare Worker compatibility date"
  type        = string
  default     = "2026-01-01"
}
