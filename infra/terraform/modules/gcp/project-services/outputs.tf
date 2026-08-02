output "project_id" {
  description = "Project ID whose services were enabled."
  value       = var.project_id
}

output "enabled_services" {
  description = "Services/APIs enabled by this module."
  value       = sort(tolist(local.services))
}

output "service_ids" {
  description = "Resource IDs of the enabled services (usable as a depends_on anchor)."
  value       = [for s in google_project_service.this : s.id]
}
