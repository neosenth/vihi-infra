output "cluster_id" {
  description = "GKE cluster resource ID"
  value       = module.gke_cluster.cluster_id
}

output "cluster_name" {
  description = "GKE cluster name"
  value       = module.gke_cluster.cluster_name
}

output "cluster_region" {
  description = "GCP region where the cluster is deployed"
  value       = module.gke_cluster.cluster_region
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = module.gke_cluster.cluster_endpoint
  sensitive   = true
}

output "cluster_version" {
  description = "Resolved Kubernetes version"
  value       = module.gke_cluster.cluster_version
}

output "kubeconfig_raw" {
  description = "Kubeconfig using gke-gcloud-auth-plugin exec authentication"
  value       = module.gke_cluster.kubeconfig_raw
  sensitive   = true
}

output "gcloud_get_credentials_command" {
  description = "Command to configure kubectl credentials for the GKE cluster"
  value       = module.gke_cluster.gcloud_get_credentials_command
}

output "kubeconfig_write_command" {
  description = "Command to write kubeconfig into envs/prod/kubeconfig.yaml"
  value       = "terraform output -raw kubeconfig_raw > kubeconfig.yaml"
}

output "cluster_network_name" {
  description = "Dedicated GKE VPC name"
  value       = module.gke_cluster.network_name
}

output "cluster_subnet_name" {
  description = "Dedicated GKE subnet name"
  value       = module.gke_cluster.subnet_name
}

output "cluster_node_pool_name" {
  description = "GKE worker node pool name"
  value       = module.gke_cluster.node_pool_name
}

output "cluster_node_service_account_email" {
  description = "GKE node service account email"
  value       = module.gke_cluster.node_service_account_email
}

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
