variable "bucket_name" {
  description = "S3 bucket name for MediaConvert staging artifacts"
  type        = string
}

variable "object_expiration_days" {
  description = "Days to retain staging objects before cleanup"
  type        = number
  default     = 2
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
