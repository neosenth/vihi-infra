terraform {
  required_providers {
    cloudflare = {
      source = "cloudflare/cloudflare"
    }
  }
}

resource "cloudflare_queue" "primary" {
  account_id = var.account_id
  queue_name = var.queue_name
}

resource "cloudflare_queue" "dlq" {
  account_id = var.account_id
  queue_name = var.dlq_queue_name
}

resource "cloudflare_r2_bucket_event_notification" "input_create_events" {
  account_id  = var.account_id
  bucket_name = var.input_bucket_name
  queue_id    = cloudflare_queue.primary.id

  rules = [
    {
      actions = ["PutObject", "CompleteMultipartUpload", "CopyObject"]
      prefix  = "videos/"
      suffix  = ".mp4"
    },
    {
      actions = ["PutObject", "CompleteMultipartUpload", "CopyObject"]
      prefix  = "videos/"
      suffix  = ".MP4"
    },
    {
      actions = ["PutObject", "CompleteMultipartUpload", "CopyObject"]
      prefix  = "videos/"
      suffix  = ".mov"
    },
    {
      actions = ["PutObject", "CompleteMultipartUpload", "CopyObject"]
      prefix  = "videos/"
      suffix  = ".MOV"
    }
  ]
}

resource "cloudflare_queue_consumer" "worker_consumer" {
  account_id        = var.account_id
  queue_id          = cloudflare_queue.primary.id
  type              = "worker"
  script_name       = var.worker_script_name
  dead_letter_queue = cloudflare_queue.dlq.id

  settings = {
    batch_size       = 10
    max_retries      = 3
    max_wait_time_ms = 5000
    retry_delay      = 0
  }

  lifecycle {
    ignore_changes = [
      script_name,
    ]
  }
}
