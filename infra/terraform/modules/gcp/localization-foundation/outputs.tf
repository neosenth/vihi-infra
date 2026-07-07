output "project_id" {
  description = "Project ID hosting localization resources."
  value       = var.project_id
}

output "enabled_services" {
  description = "Enabled GCP services/APIs."
  value       = sort(tolist(local.enabled_services))
}

output "speech_staging_bucket_name" {
  description = "Speech staging bucket name."
  value       = google_storage_bucket.speech_staging.name
}

output "glossary_bucket_name" {
  description = "Glossary asset bucket name."
  value       = google_storage_bucket.glossary_assets.name
}

output "transcript_output_bucket_name" {
  description = "Transcript output bucket name when enabled."
  value       = var.create_transcript_output_bucket ? google_storage_bucket.transcript_output[0].name : null
}

output "server_service_account_email" {
  description = "Localization server service account email."
  value       = google_service_account.server.email
}

output "worker_service_account_email" {
  description = "Localization worker service account email."
  value       = google_service_account.worker.email
}

output "server_service_account_member" {
  description = "IAM member string for the localization server service account."
  value       = "serviceAccount:${google_service_account.server.email}"
}

output "worker_service_account_member" {
  description = "IAM member string for the localization worker service account."
  value       = "serviceAccount:${google_service_account.worker.email}"
}

output "server_service_account_key_name" {
  description = "Generated localization server service account key resource name when bootstrap keys are enabled."
  value       = var.create_runtime_service_account_keys ? google_service_account_key.server[0].name : null
}

output "worker_service_account_key_name" {
  description = "Generated localization worker service account key resource name when bootstrap keys are enabled."
  value       = var.create_runtime_service_account_keys ? google_service_account_key.worker[0].name : null
}

output "server_runtime_secret_name" {
  description = "Secret Manager secret name reserved for server runtime credentials/bootstrap values."
  value       = var.create_runtime_secret_containers ? google_secret_manager_secret.server_runtime_credentials[0].secret_id : null
}

output "worker_runtime_secret_name" {
  description = "Secret Manager secret name reserved for worker runtime credentials/bootstrap values."
  value       = var.create_runtime_secret_containers ? google_secret_manager_secret.worker_runtime_credentials[0].secret_id : null
}

output "server_runtime_secret_version_name" {
  description = "Secret Manager secret version resource name containing the server service account JSON when bootstrap key storage is enabled."
  value       = var.create_runtime_secret_containers && var.create_runtime_service_account_keys && var.store_service_account_keys_in_runtime_secrets ? google_secret_manager_secret_version.server_runtime_credentials[0].name : null
}

output "worker_runtime_secret_version_name" {
  description = "Secret Manager secret version resource name containing the worker service account JSON when bootstrap key storage is enabled."
  value       = var.create_runtime_secret_containers && var.create_runtime_service_account_keys && var.store_service_account_keys_in_runtime_secrets ? google_secret_manager_secret_version.worker_runtime_credentials[0].name : null
}
