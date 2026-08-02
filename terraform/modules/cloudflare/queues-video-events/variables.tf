variable "account_id" {
  description = "Cloudflare account id"
  type        = string
}

variable "input_bucket_name" {
  description = "R2 input bucket name for event notification source"
  type        = string
}

variable "queue_name" {
  description = "Primary queue name for R2 object-created events"
  type        = string
}

variable "dlq_queue_name" {
  description = "Dead-letter queue name"
  type        = string
}

variable "worker_script_name" {
  description = "Cloudflare Worker script name that consumes queue messages"
  type        = string
}
