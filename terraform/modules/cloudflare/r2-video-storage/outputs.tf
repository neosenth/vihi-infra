output "input_bucket_name" {
  description = "R2 input bucket name"
  value       = cloudflare_r2_bucket.input.name
}

output "final_bucket_name" {
  description = "R2 final bucket name"
  value       = cloudflare_r2_bucket.final.name
}
