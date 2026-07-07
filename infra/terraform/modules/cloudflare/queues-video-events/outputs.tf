output "queue_id" {
  description = "Primary Cloudflare queue id"
  value       = cloudflare_queue.primary.id
}

output "queue_name" {
  description = "Primary Cloudflare queue name"
  value       = cloudflare_queue.primary.queue_name
}

output "dlq_id" {
  description = "Dead-letter queue id"
  value       = cloudflare_queue.dlq.id
}
