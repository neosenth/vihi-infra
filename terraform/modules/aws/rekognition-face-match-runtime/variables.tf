variable "iam_user_name" {
  description = "IAM user name for the face match runtime."
  type        = string
}

variable "create_access_key" {
  description = "When true, create a Terraform-managed access key for the runtime IAM user."
  type        = bool
  default     = true
}

variable "aws_region" {
  description = "AWS region where Rekognition calls are allowed."
  type        = string
}

variable "tags" {
  description = "Resource tags."
  type        = map(string)
  default     = {}
}
