output "job_template_name" {
  description = "MediaConvert job template name"
  value       = var.template_name
}

output "job_template_arn" {
  description = "MediaConvert job template ARN"
  value       = "arn:aws:mediaconvert:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:jobTemplates/${var.template_name}"
}
