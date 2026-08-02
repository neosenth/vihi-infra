terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}

resource "cloudflare_r2_custom_domain" "this" {
  account_id  = var.account_id
  bucket_name = var.bucket_name
  zone_id     = var.zone_id
  domain      = var.domain
  enabled     = true
  min_tls     = "1.2"
}
