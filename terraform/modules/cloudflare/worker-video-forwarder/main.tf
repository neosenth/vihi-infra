terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}

locals {
  script_content = templatefile("${path.module}/templates/queue_forwarder.js.tftpl", {
    lambda_url   = var.lambda_url
    bearer_token = var.bearer_token
  })
}

resource "cloudflare_workers_script" "this" {
  account_id         = var.account_id
  script_name        = var.script_name
  content            = local.script_content
  main_module        = "worker.js"
  compatibility_date = var.compatibility_date
}
