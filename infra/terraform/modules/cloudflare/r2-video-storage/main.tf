terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}

resource "cloudflare_r2_bucket" "input" {
  account_id = var.account_id
  name       = var.input_bucket_name
}

resource "cloudflare_r2_bucket" "final" {
  account_id = var.account_id
  name       = var.final_bucket_name
}

resource "cloudflare_r2_bucket_lifecycle" "input" {
  account_id  = var.account_id
  bucket_name = cloudflare_r2_bucket.input.name

  rules = [
    {
      enabled = true
      id      = "expire-upload-staging"
      conditions = {
        prefix = "videos/"
      }
      delete_objects_transition = {
        condition = {
          type    = "Age"
          max_age = var.input_object_retention_days * 86400
        }
      }
    }
  ]
}
