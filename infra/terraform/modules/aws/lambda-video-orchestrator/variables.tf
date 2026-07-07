variable "function_name" {
  description = "Lambda function name"
  type        = string
}

variable "role_arn" {
  description = "IAM role ARN for Lambda execution"
  type        = string
}

variable "artifact_bucket" {
  description = "S3 bucket containing Lambda zip artifact"
  type        = string
}

variable "artifact_key" {
  description = "S3 key for Lambda zip artifact"
  type        = string
}

variable "artifact_object_version" {
  description = "Optional S3 object version for deterministic Lambda updates"
  type        = string
  default     = null
}

variable "runtime" {
  description = "Lambda runtime"
  type        = string
}

variable "handler" {
  description = "Lambda handler"
  type        = string
}

variable "timeout_seconds" {
  description = "Lambda timeout in seconds"
  type        = number
}

variable "memory_size_mb" {
  description = "Lambda memory size in MB"
  type        = number
}

variable "reserved_concurrency" {
  description = "Reserved concurrency for Lambda"
  type        = number
  default     = null
  nullable    = true
}

variable "environment_variables" {
  description = "Lambda environment variables"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
