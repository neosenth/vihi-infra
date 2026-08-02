output "script_name" {
  description = "Cloudflare Worker script name"
  value       = cloudflare_workers_script.this.script_name
}

output "route_pattern" {
  description = "Cloudflare Worker route pattern"
  value       = cloudflare_workers_route.this.pattern
}
