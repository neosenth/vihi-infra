output "bucket_name" {
  description = "S3 bucket where artifact is uploaded"
  value       = aws_s3_object.artifact.bucket
}

output "object_key" {
  description = "S3 object key of uploaded artifact"
  value       = aws_s3_object.artifact.key
}

output "object_version_id" {
  description = "Uploaded artifact version id (if bucket versioning is enabled)"
  value       = aws_s3_object.artifact.version_id
}

output "build_hash" {
  description = "Deterministic hash of source files used for rebuild trigger"
  value       = local.source_hash
}
