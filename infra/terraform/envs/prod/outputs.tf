output "video_pipeline_enabled" {
  description = "Whether cross-cloud video pipeline resources are enabled"
  value       = var.enable_video_pipeline
}

output "aws_video_staging_bucket_name" {
  description = "S3 staging bucket name for video processing"
  value       = var.enable_video_pipeline ? module.aws_s3_video_staging[0].bucket_name : null
}

output "aws_mediaconvert_queue_arn" {
  description = "MediaConvert queue ARN used by Lambda"
  value       = var.enable_video_pipeline ? module.aws_mediaconvert_queue[0].queue_arn : null
}

output "aws_mediaconvert_job_template_arn" {
  description = "MediaConvert job template ARN used by Lambda"
  value       = var.enable_video_pipeline ? module.aws_mediaconvert_job_template[0].job_template_arn : null
}

output "aws_video_lambda_name" {
  description = "Video orchestrator Lambda function name"
  value       = var.enable_video_pipeline ? module.aws_lambda_video_orchestrator[0].function_name : null
}

output "aws_video_lambda_ingest_url" {
  description = "Lambda function URL used by Cloudflare queue-forwarder worker"
  value       = var.enable_video_pipeline && var.cloudflare_manage_worker_script ? module.aws_lambda_video_orchestrator_url[0].function_url : null
}

output "cloudflare_r2_input_bucket_name" {
  description = "Cloudflare R2 input bucket name"
  value       = var.enable_video_pipeline ? module.cloudflare_r2_video_storage[0].input_bucket_name : null
}

output "cloudflare_r2_final_bucket_name" {
  description = "Cloudflare R2 final assets bucket name"
  value       = var.enable_video_pipeline ? module.cloudflare_r2_video_storage[0].final_bucket_name : null
}

output "cloudflare_r2_postgres_backup_bucket_name" {
  description = "Cloudflare R2 PostgreSQL backup bucket name"
  value       = module.cloudflare_r2_postgres_backup.bucket_name
}

output "cloudflare_r2_verification_artifacts_bucket_name" {
  description = "Cloudflare R2 identity verification artifacts bucket name"
  value       = module.cloudflare_r2_verification_artifacts.bucket_name
}

output "cloudflare_r2_verification_artifacts_endpoint" {
  description = "Cloudflare R2 S3-compatible endpoint for identity verification artifacts"
  value       = module.cloudflare_r2_verification_artifacts.s3_compatible_endpoint
}

output "rekognition_face_match_region" {
  description = "AWS region used for Rekognition face match."
  value       = var.enable_rekognition_face_match ? module.aws_rekognition_face_match_runtime[0].aws_region : null
}

output "rekognition_face_match_access_key_id" {
  description = "AWS access key id for the Rekognition face match runtime."
  value       = var.enable_rekognition_face_match ? module.aws_rekognition_face_match_runtime[0].access_key_id : null
  sensitive   = true
}

output "rekognition_face_match_secret_access_key" {
  description = "AWS secret access key for the Rekognition face match runtime."
  value       = var.enable_rekognition_face_match ? module.aws_rekognition_face_match_runtime[0].secret_access_key : null
  sensitive   = true
}

output "cloudflare_video_queue_id" {
  description = "Cloudflare queue id receiving R2 events"
  value       = var.enable_video_pipeline ? module.cloudflare_queues_video_events[0].queue_id : null
}

output "localization_gcp_enabled" {
  description = "Whether Google Cloud localization resources are enabled."
  value       = var.enable_localization_gcp
}

output "localization_gcp_project_id" {
  description = "Google Cloud project ID used for localization resources."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].project_id : null
}

output "localization_gcp_enabled_services" {
  description = "Enabled Google Cloud services/APIs for localization."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].enabled_services : []
}

output "localization_gcp_speech_staging_bucket_name" {
  description = "Speech staging GCS bucket name."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].speech_staging_bucket_name : null
}

output "localization_gcp_glossary_bucket_name" {
  description = "Glossary asset GCS bucket name."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].glossary_bucket_name : null
}

output "localization_gcp_transcript_output_bucket_name" {
  description = "Transcript output GCS bucket name when enabled."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].transcript_output_bucket_name : null
}

output "localization_gcp_server_service_account_email" {
  description = "Localization server Google service account email."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].server_service_account_email : null
}

output "localization_gcp_worker_service_account_email" {
  description = "Localization worker Google service account email."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].worker_service_account_email : null
}

output "localization_gcp_server_runtime_secret_name" {
  description = "Secret Manager secret name reserved for server runtime credentials/bootstrap values."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].server_runtime_secret_name : null
}

output "localization_gcp_worker_runtime_secret_name" {
  description = "Secret Manager secret name reserved for worker runtime credentials/bootstrap values."
  value       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].worker_runtime_secret_name : null
}

################################################################################
# Serverless platform
################################################################################

output "serverless_platform_enabled" {
  description = "Whether the Cloud Run serverless platform is managed here."
  value       = var.enable_serverless_platform
}

output "artifact_registry_docker_repository_url" {
  description = "Base image path for the packed vihi-app image."
  value       = local.serverless_enabled ? module.gcp_artifact_registry[0].docker_repository_url : null
}

output "cloud_run_service_uri" {
  description = "Default *.run.app URL for the packed Cloud Run service (origin for Cloudflare / domain mappings)."
  value       = local.serverless_enabled ? module.gcp_cloud_run_app[0].service_uri : null
}

output "cloud_run_service_name" {
  description = "Cloud Run service name."
  value       = local.serverless_enabled ? module.gcp_cloud_run_app[0].service_name : null
}

output "cloud_run_migrate_job_name" {
  description = "Cloud Run migrate job name."
  value       = local.serverless_enabled ? module.gcp_cloud_run_app[0].migrate_job_name : null
}

output "cloud_run_runtime_service_account_email" {
  description = "Runtime service account used by the Cloud Run service and migrate job."
  value       = local.serverless_enabled ? module.gcp_cloud_run_app[0].runtime_service_account_email : null
}

output "cloud_run_tick_job_name" {
  description = "Cloud Scheduler tick job name."
  value       = local.serverless_enabled ? module.gcp_cloud_run_app[0].tick_job_name : null
}

output "github_wif_provider_name" {
  description = "workload_identity_provider value for google-github-actions/auth."
  value       = local.serverless_enabled && var.enable_github_wif ? module.gcp_github_wif[0].provider_name : null
}

output "github_wif_deployer_service_account_email" {
  description = "service_account value for google-github-actions/auth."
  value       = local.serverless_enabled && var.enable_github_wif ? module.gcp_github_wif[0].deployer_service_account_email : null
}

output "github_actions_auth_snippet" {
  description = "Ready-to-paste auth step for the CI workflow in B-vihi-platform-ops."
  value       = local.serverless_enabled && var.enable_github_wif ? module.gcp_github_wif[0].github_actions_auth_snippet : null
}

output "billing_budget_names" {
  description = "Managed Cloud Billing budget resource names."
  value       = local.serverless_enabled && var.enable_billing_budgets ? module.gcp_billing_budgets[0].budget_names : null
}

output "neon_managed" {
  description = "Whether the Neon project is managed by Terraform in this workspace (requires neon_api_key)."
  value       = local.neon_enabled
}

output "neon_database_host_pooled" {
  description = "Neon POOLED host used as DB_HOST by the packed container."
  value       = local.neon_db_host_pooled
}

output "neon_databases" {
  description = "Neon databases managed by Terraform."
  value       = local.neon_enabled ? module.neon_project[0].databases : []
}

output "neon_import_commands" {
  description = "Exact `terraform import` commands for adopting the hand-made Neon project, databases and roles."
  value       = local.neon_enabled ? module.neon_project[0].import_commands : []
}
