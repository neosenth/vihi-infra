output "iam_user_name" {
  description = "IAM user name."
  value       = aws_iam_user.this.name
}

output "aws_region" {
  description = "Allowed AWS Rekognition region."
  value       = var.aws_region
}

output "access_key_id" {
  description = "Runtime AWS access key id."
  value       = var.create_access_key ? aws_iam_access_key.this[0].id : null
  sensitive   = true
}

output "secret_access_key" {
  description = "Runtime AWS secret access key."
  value       = var.create_access_key ? aws_iam_access_key.this[0].secret : null
  sensitive   = true
}
