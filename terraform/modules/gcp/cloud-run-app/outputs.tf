output "service_name" {
  description = "Cloud Run service name."
  value       = google_cloud_run_v2_service.app.name
}

output "service_uri" {
  description = "Default *.run.app URL of the Cloud Run service (Cloudflare/domain-mapping origin)."
  value       = google_cloud_run_v2_service.app.uri
}

output "service_location" {
  description = "Cloud Run region."
  value       = google_cloud_run_v2_service.app.location
}

output "runtime_service_account_email" {
  description = "Runtime service account email."
  value       = google_service_account.runtime.email
}

output "runtime_service_account_name" {
  description = "Runtime service account fully qualified name (projects/<p>/serviceAccounts/<email>)."
  value       = google_service_account.runtime.name
}

output "runtime_service_account_member" {
  description = "IAM member string for the runtime service account."
  value       = local.runtime_member
}

output "migrate_job_name" {
  description = "Cloud Run migrate job name when enabled."
  value       = var.enable_migrate_job ? google_cloud_run_v2_job.migrate[0].name : null
}

output "tick_job_name" {
  description = "Cloud Scheduler tick job name when enabled."
  value       = var.enable_tick_scheduler ? google_cloud_scheduler_job.tick[0].name : null
}

output "managed_secret_ids" {
  description = "Secret Manager secret containers managed by this module."
  value       = sort([for s in google_secret_manager_secret.app : s.secret_id])
}
