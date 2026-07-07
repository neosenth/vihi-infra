output "script_name" {
  description = "Cloudflare Worker script name"
  value       = cloudflare_workers_script.this.script_name
}
