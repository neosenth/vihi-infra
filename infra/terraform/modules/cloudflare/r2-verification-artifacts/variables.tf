variable "account_id" {
  description = "Cloudflare account id"
  type        = string
}

variable "bucket_name" {
  description = "Private R2 bucket name for identity verification artifacts"
  type        = string
}

variable "selfie_object_retention_days" {
  description = "Coarse R2 lifecycle retention for selfie artifacts. Status-specific retention is enforced by verification-service."
  type        = number
  default     = 180
}

variable "digio_object_retention_days" {
  description = "Coarse R2 lifecycle retention for Digio provider artifacts."
  type        = number
  default     = 90
}
