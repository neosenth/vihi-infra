module "gke_cluster" {
  source = "../../modules/gcp/gke-cluster"

  project_id                    = var.gcp_project_id
  project_name                  = var.project_name
  environment                   = var.environment
  labels                        = var.gke_labels
  enabled_services              = var.gke_enabled_services
  cluster_name                  = var.cluster_name
  region                        = var.gcp_region
  zones                         = var.gke_zones
  network_name                  = var.gke_network_name
  subnet_name                   = var.gke_subnet_name
  subnet_cidr                   = var.gke_subnet_cidr
  pods_range_name               = var.gke_pods_range_name
  pods_cidr                     = var.gke_pods_cidr
  services_range_name           = var.gke_services_range_name
  services_cidr                 = var.gke_services_cidr
  router_name                   = var.gke_router_name
  nat_name                      = var.gke_nat_name
  master_ipv4_cidr_block        = var.gke_master_ipv4_cidr_block
  master_authorized_cidr_blocks = var.gke_master_authorized_cidr_blocks
  enable_private_endpoint       = var.gke_enable_private_endpoint
  deletion_protection           = var.gke_deletion_protection
  release_channel               = var.gke_release_channel
  maintenance_start_time        = var.gke_maintenance_start_time
  maintenance_end_time          = var.gke_maintenance_end_time
  maintenance_recurrence        = var.gke_maintenance_recurrence
  node_service_account_id       = var.gke_node_service_account_id
  node_service_account_roles    = var.gke_node_service_account_roles
  node_pool_name                = var.node_pool_name
  node_machine_type             = var.gke_node_machine_type
  node_disk_type                = var.gke_node_disk_type
  node_disk_size_gb             = var.gke_node_disk_size_gb
  node_image_type               = var.gke_node_image_type
  node_count                    = var.gke_node_count
  node_min_count                = var.gke_node_min_count
  node_max_count                = var.gke_node_max_count
  node_tags                     = var.gke_node_tags
  node_enable_secure_boot       = var.gke_node_enable_secure_boot
  node_upgrade_max_surge        = var.gke_node_upgrade_max_surge
  node_upgrade_max_unavailable  = var.gke_node_upgrade_max_unavailable
}

locals {
  common_tags = {
    env        = var.environment
    project    = var.project_name
    managed_by = "terraform"
  }
  mediaconvert_job_template_name = length(trimspace(var.aws_mediaconvert_job_template_name)) > 0 ? var.aws_mediaconvert_job_template_name : "${var.aws_video_lambda_name}-template"
  worker_script_name             = var.cloudflare_manage_worker_script ? module.cloudflare_worker_video_forwarder[0].script_name : var.cloudflare_worker_script_name
  worker_lambda_url              = var.cloudflare_manage_worker_script ? module.aws_lambda_video_orchestrator_url[0].function_url : var.cloudflare_worker_lambda_url
  worker_bearer_token            = var.cloudflare_manage_worker_script ? random_password.cloudflare_worker_lambda_auth_token[0].result : var.cloudflare_worker_lambda_auth_token
}

module "gcp_localization_foundation" {
  count = var.enable_localization_gcp ? 1 : 0

  source = "../../modules/gcp/localization-foundation"

  project_id                                    = var.gcp_project_id
  project_name                                  = var.project_name
  environment                                   = var.environment
  gcp_region                                    = var.gcp_region
  labels                                        = var.gcp_localization_labels
  speech_staging_bucket_name                    = var.gcp_localization_speech_staging_bucket_name
  glossary_bucket_name                          = var.gcp_localization_glossary_bucket_name
  create_transcript_output_bucket               = var.gcp_localization_create_transcript_output_bucket
  transcript_output_bucket_name                 = var.gcp_localization_transcript_output_bucket_name
  speech_staging_retention_days                 = var.gcp_localization_speech_staging_retention_days
  transcript_output_retention_days              = var.gcp_localization_transcript_output_retention_days
  server_service_account_id                     = var.gcp_localization_server_service_account_id
  worker_service_account_id                     = var.gcp_localization_worker_service_account_id
  server_project_roles                          = var.gcp_localization_server_project_roles
  worker_project_roles                          = var.gcp_localization_worker_project_roles
  create_runtime_secret_containers              = var.gcp_localization_create_runtime_secret_containers
  server_runtime_secret_name                    = var.gcp_localization_server_runtime_secret_name
  worker_runtime_secret_name                    = var.gcp_localization_worker_runtime_secret_name
  create_runtime_service_account_keys           = var.gcp_localization_create_runtime_service_account_keys
  store_service_account_keys_in_runtime_secrets = var.gcp_localization_store_service_account_keys_in_runtime_secrets
  service_account_key_private_key_type          = var.gcp_localization_service_account_key_private_key_type
  service_account_key_public_key_type           = var.gcp_localization_service_account_key_public_key_type
}

module "aws_rekognition_face_match_runtime" {
  count = var.enable_rekognition_face_match ? 1 : 0

  source = "../../modules/aws/rekognition-face-match-runtime"

  iam_user_name     = "${var.project_name}-${var.environment}-rekognition-face-match"
  aws_region        = var.aws_region
  create_access_key = var.aws_rekognition_face_match_create_access_key
  tags              = local.common_tags
}

module "aws_s3_video_staging" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/aws/s3-video-staging"

  bucket_name = var.aws_video_staging_bucket_name
  tags        = local.common_tags
}

module "aws_mediaconvert_queue" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/aws/mediaconvert-queue"

  queue_name      = var.aws_mediaconvert_queue_name
  concurrent_jobs = var.aws_mediaconvert_queue_concurrent_jobs
  tags            = local.common_tags
}

module "aws_mediaconvert_job_template" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/aws/mediaconvert-job-template-localexec"

  template_name = local.mediaconvert_job_template_name
  category      = "vihi"
  description   = "Video pipeline template managed by Terraform"
  queue_arn     = module.aws_mediaconvert_queue[0].queue_arn
}

module "aws_iam_video_orchestrator" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/aws/iam-video-orchestrator"

  role_name              = "${var.aws_video_lambda_name}-role"
  mediaconvert_role_name = "${var.aws_video_lambda_name}-mediaconvert-role"
  staging_bucket_arn     = module.aws_s3_video_staging[0].bucket_arn
  mediaconvert_queue_arn = module.aws_mediaconvert_queue[0].queue_arn
  tags                   = local.common_tags
}

module "aws_s3_lambda_artifacts" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/aws/s3-artifact-bucket"

  bucket_name = var.aws_video_lambda_artifact_bucket
  tags        = local.common_tags
}

module "aws_lambda_artifact_video_orchestrator" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/aws/lambda-artifact"

  bucket_name       = module.aws_s3_lambda_artifacts[0].bucket_name
  object_key        = var.aws_video_lambda_artifact_key
  source_dir        = var.aws_video_lambda_source_dir
  build_command     = var.aws_video_lambda_build_command
  artifact_filename = var.aws_video_lambda_artifact_filename
  source_glob       = var.aws_video_lambda_source_glob
}

module "aws_lambda_video_orchestrator" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/aws/lambda-video-orchestrator"

  function_name           = var.aws_video_lambda_name
  role_arn                = module.aws_iam_video_orchestrator[0].role_arn
  artifact_bucket         = module.aws_lambda_artifact_video_orchestrator[0].bucket_name
  artifact_key            = module.aws_lambda_artifact_video_orchestrator[0].object_key
  artifact_object_version = module.aws_lambda_artifact_video_orchestrator[0].object_version_id
  runtime                 = var.aws_video_lambda_runtime
  handler                 = var.aws_video_lambda_handler
  timeout_seconds         = var.aws_video_lambda_timeout_seconds
  memory_size_mb          = var.aws_video_lambda_memory_mb
  reserved_concurrency    = var.aws_video_lambda_reserved_concurrency
  environment_variables = merge(
    var.aws_video_lambda_environment,
    {
      VIDEO_STAGING_BUCKET       = module.aws_s3_video_staging[0].bucket_name
      MEDIACONVERT_QUEUE_ARN     = module.aws_mediaconvert_queue[0].queue_arn
      MEDIACONVERT_QUEUE_NAME    = module.aws_mediaconvert_queue[0].queue_name
      MEDIACONVERT_JOB_TEMPLATE  = module.aws_mediaconvert_job_template[0].job_template_arn
      MEDIACONVERT_ROLE_ARN      = module.aws_iam_video_orchestrator[0].mediaconvert_role_arn
      WORKER_INGEST_BEARER_TOKEN = local.worker_bearer_token
    }
  )
  tags = local.common_tags
}

resource "random_password" "cloudflare_worker_lambda_auth_token" {
  count = var.enable_video_pipeline && var.cloudflare_manage_worker_script ? 1 : 0

  length  = 64
  special = false
}

module "aws_lambda_video_orchestrator_url" {
  count = var.enable_video_pipeline && var.cloudflare_manage_worker_script ? 1 : 0

  source = "../../modules/aws/lambda-function-url"

  function_name = module.aws_lambda_video_orchestrator[0].function_name
}

resource "aws_cloudwatch_event_rule" "mediaconvert_job_state_change" {
  count = var.enable_video_pipeline ? 1 : 0

  name        = "${var.aws_video_lambda_name}-mediaconvert-state"
  description = "Invoke orchestrator lambda on MediaConvert terminal states"
  event_pattern = jsonencode({
    source      = ["aws.mediaconvert"]
    detail-type = ["MediaConvert Job State Change"]
    detail = {
      status = ["COMPLETE", "ERROR", "CANCELED"]
    }
  })
}

resource "aws_cloudwatch_event_target" "mediaconvert_job_state_change_lambda" {
  count = var.enable_video_pipeline ? 1 : 0

  rule = aws_cloudwatch_event_rule.mediaconvert_job_state_change[0].name
  arn  = module.aws_lambda_video_orchestrator[0].function_arn
}

resource "aws_lambda_permission" "allow_eventbridge_mediaconvert" {
  count = var.enable_video_pipeline ? 1 : 0

  statement_id  = "AllowExecutionFromEventBridgeMediaConvert"
  action        = "lambda:InvokeFunction"
  function_name = module.aws_lambda_video_orchestrator[0].function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.mediaconvert_job_state_change[0].arn
}

module "cloudflare_r2_video_storage" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/cloudflare/r2-video-storage"

  account_id        = var.cloudflare_account_id
  input_bucket_name = var.cloudflare_r2_input_bucket_name
  final_bucket_name = var.cloudflare_r2_final_bucket_name
}

module "cloudflare_r2_postgres_backup" {
  source = "../../modules/cloudflare/r2-bucket"

  account_id  = var.cloudflare_account_id
  bucket_name = var.cloudflare_r2_postgres_backup_bucket_name
}

module "cloudflare_r2_verification_artifacts" {
  source = "../../modules/cloudflare/r2-verification-artifacts"

  account_id  = var.cloudflare_account_id
  bucket_name = var.cloudflare_r2_verification_artifacts_bucket_name
}

module "cloudflare_queues_video_events" {
  count = var.enable_video_pipeline ? 1 : 0

  source = "../../modules/cloudflare/queues-video-events"

  account_id         = var.cloudflare_account_id
  input_bucket_name  = module.cloudflare_r2_video_storage[0].input_bucket_name
  queue_name         = var.cloudflare_queue_name
  dlq_queue_name     = var.cloudflare_queue_dlq_name
  worker_script_name = local.worker_script_name
}

module "cloudflare_worker_video_forwarder" {
  count = var.enable_video_pipeline && var.cloudflare_manage_worker_script ? 1 : 0

  source = "../../modules/cloudflare/worker-video-forwarder"

  account_id   = var.cloudflare_account_id
  script_name  = var.cloudflare_worker_script_name
  lambda_url   = local.worker_lambda_url
  bearer_token = local.worker_bearer_token
}

module "cloudflare_worker_media_auth" {
  count = var.enable_video_pipeline ? 1 : 0

  source     = "../../modules/cloudflare/worker-media-auth"
  depends_on = [module.cloudflare_r2_video_storage]

  account_id            = var.cloudflare_account_id
  zone_id               = var.cloudflare_zone_id
  script_name           = var.cloudflare_media_worker_script_name
  bucket_name           = var.cloudflare_r2_final_bucket_name
  route_pattern         = var.cloudflare_media_worker_route_pattern
  allowed_origins       = var.cloudflare_media_worker_allowed_origins
  media_cdn_auth_secret = var.cloudflare_media_cdn_auth_secret
  compatibility_date    = var.cloudflare_media_worker_compatibility_date
}
