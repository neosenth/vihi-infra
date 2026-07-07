output "domain" {
  description = "Custom delivery domain"
  value       = cloudflare_r2_custom_domain.this.domain
}

output "status" {
  description = "Custom domain status"
  value       = cloudflare_r2_custom_domain.this.status
}
