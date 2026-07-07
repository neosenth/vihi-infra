output "role_name" {
  description = "IAM role name"
  value       = aws_iam_role.this.name
}

output "role_arn" {
  description = "IAM role ARN"
  value       = aws_iam_role.this.arn
}

output "mediaconvert_role_arn" {
  description = "IAM role ARN used by MediaConvert job execution"
  value       = aws_iam_role.mediaconvert.arn
}
