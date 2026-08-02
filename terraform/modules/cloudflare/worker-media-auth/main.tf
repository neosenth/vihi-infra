terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}

locals {
  script_content = templatefile("${path.module}/templates/media_auth_worker.js.tftpl", {})
  cdn_hostname   = trimsuffix(var.route_pattern, "/*")
}

resource "cloudflare_workers_script" "this" {
  account_id         = var.account_id
  script_name        = var.script_name
  content            = local.script_content
  main_module        = "worker.js"
  compatibility_date = var.compatibility_date

  bindings = [
    {
      name        = "MEDIA_BUCKET"
      type        = "r2_bucket"
      bucket_name = var.bucket_name
    },
    {
      name = "ALLOWED_ORIGINS"
      type = "plain_text"
      text = var.allowed_origins
    },
    {
      name = "MEDIA_CDN_AUTH_SECRET"
      type = "secret_text"
      text = var.media_cdn_auth_secret
    }
  ]
}

resource "cloudflare_workers_route" "this" {
  zone_id = var.zone_id
  pattern = var.route_pattern
  script  = cloudflare_workers_script.this.script_name
}

resource "cloudflare_dns_record" "media_cdn" {
  zone_id = var.zone_id
  name    = local.cdn_hostname
  type    = "AAAA"
  content = "100::"
  proxied = true
  ttl     = 1
  comment = "Proxied record for media CDN worker route"
}
