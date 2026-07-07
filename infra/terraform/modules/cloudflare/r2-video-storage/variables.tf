variable "account_id" {
  description = "Cloudflare account id"
  type        = string
}

variable "input_bucket_name" {
  description = "R2 bucket name for uploaded input videos"
  type        = string
}

variable "final_bucket_name" {
  description = "R2 bucket name for final transcoded assets"
  type        = string
}

variable "input_object_retention_days" {
  description = "Retention period for input objects in days"
  type        = number
  default     = 3
}
