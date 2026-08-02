variable "queue_name" {
  description = "MediaConvert queue name"
  type        = string
}

variable "description" {
  description = "MediaConvert queue description"
  type        = string
  default     = "Video transcoding queue"
}

variable "concurrent_jobs" {
  description = "Maximum concurrent jobs for this queue"
  type        = number
  default     = 5
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
