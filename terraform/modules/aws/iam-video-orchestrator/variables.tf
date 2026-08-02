variable "role_name" {
  description = "IAM role name for the video orchestrator Lambda"
  type        = string
}

variable "mediaconvert_role_name" {
  description = "IAM role name used by MediaConvert jobs for S3 access"
  type        = string
}

variable "staging_bucket_arn" {
  description = "S3 staging bucket ARN"
  type        = string
}

variable "mediaconvert_queue_arn" {
  description = "MediaConvert queue ARN"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
