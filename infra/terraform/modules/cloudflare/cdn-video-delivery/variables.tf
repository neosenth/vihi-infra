variable "account_id" {
  description = "Cloudflare account id"
  type        = string
}

variable "zone_id" {
  description = "Cloudflare zone id"
  type        = string
}

variable "bucket_name" {
  description = "R2 bucket name for final video delivery"
  type        = string
}

variable "domain" {
  description = "Custom domain to bind to R2 bucket"
  type        = string
}
