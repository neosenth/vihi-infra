output "queue_id" {
  description = "MediaConvert queue id"
  value       = aws_media_convert_queue.this.id
}

output "queue_name" {
  description = "MediaConvert queue name"
  value       = aws_media_convert_queue.this.name
}

output "queue_arn" {
  description = "MediaConvert queue ARN"
  value       = aws_media_convert_queue.this.arn
}
