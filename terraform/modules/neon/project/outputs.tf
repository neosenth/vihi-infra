output "project_id" {
  description = "Neon project ID."
  value       = neon_project.this.id
}

output "default_branch_id" {
  description = "Default branch ID."
  value       = neon_project.this.default_branch_id
}

output "database_host" {
  description = "Direct (non-pooled) database host."
  value       = neon_project.this.database_host
}

output "database_host_pooler" {
  description = "Pooled database host, for clients compatible with transaction pooling. The packed lib/pq services use database_host instead."
  value       = neon_project.this.database_host_pooler
}

output "database_user" {
  description = "Default branch owner role name."
  value       = neon_project.this.database_user
}

output "database_password" {
  description = "Default branch owner role password."
  value       = neon_project.this.database_password
  sensitive   = true
}

output "connection_uri_pooler" {
  description = "Pooled connection URI including credentials."
  value       = neon_project.this.connection_uri_pooler
  sensitive   = true
}

output "databases" {
  description = "Managed database names."
  value       = sort([for d in neon_database.this : d.name])
}

output "import_commands" {
  description = "Exact `terraform import` commands for adopting the existing Neon project, its databases and roles."
  value = concat(
    ["terraform import 'module.neon_project[0].neon_project.this' '${local.import_project_id}'"],
    [for d in var.databases : "terraform import 'module.neon_project[0].neon_database.this[\"${d}\"]' '${local.import_project_id}/${local.import_branch_id}/${d}'"],
    [for r in var.roles : "terraform import 'module.neon_project[0].neon_role.this[\"${r}\"]' '${local.import_project_id}/${local.import_branch_id}/${r}'"],
  )
}
