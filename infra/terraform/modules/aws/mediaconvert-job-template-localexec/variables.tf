variable "template_name" {
  description = "MediaConvert job template name"
  type        = string
}

variable "category" {
  description = "MediaConvert job template category"
  type        = string
  default     = "vihi"
}

variable "description" {
  description = "MediaConvert job template description"
  type        = string
  default     = "Managed by Terraform local-exec"
}

variable "queue_arn" {
  description = "Optional MediaConvert queue ARN to associate with template"
  type        = string
  default     = ""
}
