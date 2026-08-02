output "bucket_name" {
  description = "Private R2 verification artifacts bucket name"
  value       = cloudflare_r2_bucket.this.name
}

output "s3_compatible_endpoint" {
  description = "Cloudflare R2 S3-compatible endpoint for verification-service"
  value       = "https://${var.account_id}.r2.cloudflarestorage.com"
}
