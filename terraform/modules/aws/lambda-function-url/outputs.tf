output "function_url" {
  description = "Public Lambda function URL"
  value       = aws_lambda_function_url.this.function_url
}
