terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

resource "aws_media_convert_queue" "this" {
  name            = var.queue_name
  pricing_plan    = "ON_DEMAND"
  status          = "ACTIVE"
  concurrent_jobs = var.concurrent_jobs
  description     = var.description
  tags            = var.tags
}
