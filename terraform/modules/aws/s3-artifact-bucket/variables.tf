variable "bucket_name" {
  description = "S3 bucket name for Lambda artifact storage"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
