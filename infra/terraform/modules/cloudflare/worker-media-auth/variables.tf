variable "account_id" {
  description = "Cloudflare account id"
  type        = string
}

variable "zone_id" {
  description = "Cloudflare zone id used for worker route"
  type        = string
}

variable "script_name" {
  description = "Cloudflare Worker script name"
  type        = string
}

variable "bucket_name" {
  description = "R2 bucket bound as MEDIA_BUCKET"
  type        = string
}

variable "route_pattern" {
  description = "Worker route pattern, e.g. media.prod.vihi.neosenth.com/*"
  type        = string
}

variable "allowed_origins" {
  description = "Comma-separated CORS allowlist"
  type        = string
}

variable "media_cdn_auth_secret" {
  description = "Shared JWT secret for media auth validation"
  type        = string
  sensitive   = true
}

variable "compatibility_date" {
  description = "Cloudflare Worker compatibility date"
  type        = string
  default     = "2026-01-01"
}
