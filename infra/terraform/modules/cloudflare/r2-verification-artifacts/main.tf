terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}

resource "cloudflare_r2_bucket" "this" {
  account_id = var.account_id
  name       = var.bucket_name
}

resource "cloudflare_r2_bucket_lifecycle" "this" {
  account_id  = var.account_id
  bucket_name = cloudflare_r2_bucket.this.name

  rules = [
    {
      enabled = true
      id      = "expire-digio-provider-artifacts"
      conditions = {
        prefix = "verification/provider/digio/"
      }
      delete_objects_transition = {
        condition = {
          type    = "Age"
          max_age = var.digio_object_retention_days * 86400
        }
      }
    },
    {
      enabled = true
      id      = "expire-selfie-artifacts"
      conditions = {
        prefix = "verification/selfie/"
      }
      delete_objects_transition = {
        condition = {
          type    = "Age"
          max_age = var.selfie_object_retention_days * 86400
        }
      }
    }
  ]
}
