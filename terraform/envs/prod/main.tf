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

  ############################################################################
  # Serverless platform (SERVERLESS_MIGRATION_PLAN.md Phase 3)
  ############################################################################

  serverless_enabled = var.enable_serverless_platform

  # The Neon module needs an org API key. Without one the rest of the stack must
  # still plan cleanly, so the module is switched off and DB_HOST falls back to
  # the literal in tfvars.
  # nonsensitive(): only the PRESENCE of the key matters here. Without this the
  # sensitivity of neon_api_key taints every downstream local/output (including
  # the plain Cloud Run env map), which Terraform refuses to emit.
  neon_api_key_present = nonsensitive(length(trimspace(var.neon_api_key)) > 0)

  neon_enabled = var.enable_serverless_platform && var.enable_neon && local.neon_api_key_present

  neon_db_host_pooled = local.neon_enabled ? module.neon_project[0].database_host_pooler : var.neon_db_host_pooled
  neon_db_host_direct = local.neon_enabled ? module.neon_project[0].database_host : replace(var.neon_db_host_pooled, "-pooler.", ".")

  # Buckets are owned by module.gcp_localization_foundation. Both were deleted in
  # the manual GKE teardown and get recreated by the same apply that stands up
  # Cloud Run; the runtime SA is granted access to them by name.
  localization_speech_staging_bucket = var.enable_localization_gcp ? module.gcp_localization_foundation[0].speech_staging_bucket_name : ""
  localization_glossary_bucket       = var.enable_localization_gcp ? module.gcp_localization_foundation[0].glossary_bucket_name : ""

  # Baseline env for the packed container. Everything service-specific
  # (SERVICE_URL_*, per-service pool sizes, NATS/redis addresses, feature flags)
  # is supplied through `cloud_run_env` in tfvars so this file does not have to
  # track B-vihi-platform-ops/cloudrun/vihi-app/env/.
  cloud_run_base_env = {
    ENVIRONMENT          = var.environment
    GOOGLE_CLOUD_PROJECT = var.gcp_project_id

    # lib/pq's separate Parse/Bind exchanges are incompatible with transaction
    # pooling. Use the direct endpoint with bounded per-service connection pools
    # (3 connections each) and the packed service's single-instance limit.
    DB_HOST    = local.neon_db_host_direct
    DB_PORT    = "5432"
    DB_SSLMODE = "require"

    # Migrations run only via the vihi-migrate job (keeps cold starts fast).
    RUN_MIGRATIONS = "false"

    # In-container infrastructure (max_instances = 1 makes this coherent).
    REDIS_MODE = "single"
    REDIS_ADDR = "localhost:6379"
    NATS_URL   = "nats://localhost:4222"

    GOOGLE_SPEECH_STAGING_BUCKET = local.localization_speech_staging_bucket
    GOOGLE_GLOSSARY_BUCKET       = local.localization_glossary_bucket
  }

  cloud_run_env = merge(local.cloud_run_base_env, var.cloud_run_env)

  # ENV_VAR => Secret Manager secret. Values never enter Terraform state.
  cloud_run_secret_env = merge(
    {
      for name in var.cloud_run_secret_env_defaults :
      name => { secret = name, version = "latest" }
    },
    var.cloud_run_secret_env,
  )
}

########################################
# Serverless platform: APIs
########################################

module "gcp_project_services" {
  count = local.serverless_enabled ? 1 : 0

  source = "../../modules/gcp/project-services"

  project_id = var.gcp_project_id
  services   = var.gcp_serverless_services
}

# Cloud Build's runtime identity. Kept here rather than in a module because it
# is three IAM bindings on an account Google creates for us — there is nothing
# to encapsulate. GH_REPO_PAT (the token that fetches the private gen-SDK
# repos during a build) is a Secret Manager secret whose *value* lives only in
# Secret Manager; Terraform never sees it.
resource "google_project_iam_member" "cloud_build" {
  for_each = local.serverless_enabled && var.cloud_build_service_account != "" ? toset(var.cloud_build_roles) : toset([])

  project = var.gcp_project_id
  role    = each.value
  member  = "serviceAccount:${var.cloud_build_service_account}"
}

# Deploying a Cloud Run service means setting the identity it runs as, which
# requires actAs on that service account. Without this the deploy step fails
# with a permission error that names the runtime SA, not Cloud Build.
resource "google_service_account_iam_member" "cloud_build_acts_as_runtime" {
  count = local.serverless_enabled && var.cloud_build_service_account != "" ? 1 : 0

  service_account_id = module.gcp_cloud_run_app[0].runtime_service_account_name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${var.cloud_build_service_account}"
}

########################################
# Serverless platform: image registry
########################################

# IMPORTED -- created by hand 2026-08-02. See README-IMPORTS.md.
module "gcp_artifact_registry" {
  count = local.serverless_enabled ? 1 : 0

  source     = "../../modules/gcp/artifact-registry"
  depends_on = [module.gcp_project_services]

  project_id                 = var.gcp_project_id
  project_name               = var.project_name
  environment                = var.environment
  location                   = var.gcp_serverless_region
  repository_id              = var.gcp_artifact_registry_repository_id
  description                = var.gcp_artifact_registry_description
  delete_untagged_after_days = var.gcp_artifact_registry_delete_untagged_after_days
  keep_recent_versions       = var.gcp_artifact_registry_keep_recent_versions
}

########################################
# Serverless platform: the packed app
########################################

module "gcp_cloud_run_app" {
  count = local.serverless_enabled ? 1 : 0

  source     = "../../modules/gcp/cloud-run-app"
  depends_on = [module.gcp_project_services]

  project_id   = var.gcp_project_id
  project_name = var.project_name
  environment  = var.environment
  region       = var.gcp_serverless_region

  image        = var.cloud_run_image
  service_name = var.cloud_run_service_name

  container_port          = var.cloud_run_container_port
  cpu                     = var.cloud_run_cpu
  memory                  = var.cloud_run_memory
  min_instances           = var.cloud_run_min_instances
  max_instances           = var.cloud_run_max_instances
  concurrency             = var.cloud_run_concurrency
  request_timeout_seconds = var.cloud_run_request_timeout_seconds
  startup_cpu_boost       = var.cloud_run_startup_cpu_boost
  health_check_path       = var.cloud_run_health_check_path
  allow_unauthenticated   = true

  env        = local.cloud_run_env
  secret_env = local.cloud_run_secret_env

  # FCM's service-account JSON must land on disk (notification-service reads the
  # file, not an env var) — hence a secret volume rather than secret_env.
  secret_volumes = var.cloud_run_secret_volumes

  # IMPORTED secret containers (values are out-of-band).
  app_secret_ids              = var.cloud_run_managed_secret_ids
  extra_accessible_secret_ids = var.cloud_run_extra_accessible_secret_ids

  runtime_service_account_id = var.cloud_run_runtime_service_account_id
  project_roles              = var.cloud_run_runtime_project_roles
  speech_staging_bucket_name = local.localization_speech_staging_bucket
  glossary_bucket_name       = local.localization_glossary_bucket

  enable_migrate_job = var.cloud_run_enable_migrate_job
  migrate_job_name   = var.cloud_run_migrate_job_name

  enable_tick_scheduler = var.cloud_run_enable_tick_scheduler
  tick_url              = var.cloud_run_tick_url
  tick_schedule         = var.cloud_run_tick_schedule
}

########################################
# Serverless platform: keyless CI deploys
########################################

module "gcp_github_wif" {
  count = local.serverless_enabled && var.enable_github_wif ? 1 : 0

  source     = "../../modules/gcp/github-wif"
  depends_on = [module.gcp_project_services]

  project_id           = var.gcp_project_id
  environment          = var.environment
  github_org           = var.github_org
  allowed_repositories = var.github_wif_allowed_repositories

  grant_act_as_runtime_service_account = true
  runtime_service_account_name         = module.gcp_cloud_run_app[0].runtime_service_account_name
}

########################################
# Serverless platform: cost guardrails
########################################

# IMPORTED -- created by hand 2026-08-02. Amounts are INR (the billing account
# is rupee-denominated). See README-IMPORTS.md.
module "gcp_billing_budgets" {
  count = local.serverless_enabled && var.enable_billing_budgets ? 1 : 0

  source     = "../../modules/gcp/billing-budgets"
  depends_on = [module.gcp_project_services]

  providers = {
    google = google.billing
  }

  billing_account_id = var.gcp_billing_account_id
  filter_projects    = ["projects/${var.gcp_project_number}"]
  budgets            = var.gcp_billing_budgets
}

########################################
# Serverless platform: Neon Postgres
########################################

# IMPORTED -- project + 15 databases created by hand 2026-08-02.
module "neon_project" {
  count = local.neon_enabled ? 1 : 0

  source = "../../modules/neon/project"

  existing_project_id       = var.neon_project_id
  project_display_name      = var.neon_project_display_name
  org_id                    = var.neon_org_id
  region_id                 = var.neon_region_id
  pg_version                = var.neon_pg_version
  history_retention_seconds = var.neon_history_retention_seconds
  default_endpoint_settings = var.neon_default_endpoint_settings
  branch_id                 = var.neon_branch_id
  owner_role_name           = var.neon_owner_role_name
  databases                 = var.neon_databases
  roles                     = var.neon_roles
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

########################################
# Serverless platform: custom domains
########################################

# Cloud Run domain mappings, NOT a Cloudflare Worker proxy in front of the
# *.run.app URL. The reason is Host-based routing: Cloud Run's frontend routes
# by the request Host, so a Worker must send the run.app host upstream — and
# then Caddy inside the container no longer sees vihi.now / admin.vihi.now and
# cannot pick the right site block. A domain mapping preserves the original
# Host end to end, which is exactly what the packed container needs.
#
# Requires the domain to be verified with Google first (one-time, per account):
#   gcloud domains verify vihi.now
# Until then this is switched off and `terraform plan` stays clean.
resource "google_cloud_run_domain_mapping" "app" {
  for_each = local.serverless_enabled && var.enable_app_domain_mappings ? toset(var.app_domains) : toset([])

  project  = var.gcp_project_id
  location = var.gcp_serverless_region
  name     = each.value

  metadata {
    namespace = var.gcp_project_id
  }

  spec {
    route_name = var.cloud_run_service_name
  }
}

# DNS is derived from whatever the mapping asks for rather than hard-coded:
# Google returns A/AAAA for an apex and a CNAME for a subdomain, and the exact
# set has changed before.
#
# proxied = false is required while the mapping provisions its certificate —
# Google validates against the record it just told us to publish, and a proxied
# record resolves to Cloudflare instead. admin.vihi.now is flipped to proxied
# afterwards so Cloudflare Access can sit in front of it (see plan Phase 4.2).
locals {
  app_domain_dns_records = local.serverless_enabled && var.enable_app_domain_mappings ? merge([
    for domain, mapping in google_cloud_run_domain_mapping.app : {
      for idx, record in try(mapping.status[0].resource_records, []) :
      "${domain}/${idx}" => {
        domain = domain
        type   = record.type
        value  = record.rrdata
      }
    }
  ]...) : {}
}

resource "cloudflare_dns_record" "app" {
  for_each = local.app_domain_dns_records

  zone_id = var.cloudflare_zone_id
  name    = each.value.domain
  type    = each.value.type
  content = each.value.value
  ttl     = 300
  proxied = false
}

########################################
# Build failure alerting
########################################

# Cloud Build now runs the whole deploy pipeline, which means a failure no
# longer shows up as a red X in GitHub Actions — nothing is watching. This is
# what replaces that signal.
#
# A log-based alert rather than the Pub/Sub route: Cloud Build can publish
# build status to a `cloud-builds` topic, but consuming it needs a subscriber
# service to actually deliver anything. The audit log already carries the
# failure, so this needs no code and nothing to keep running.
#
# Filter derived empirically, not guessed: a failed build emits an audit entry
# with severity=ERROR and operation.last=true. Verified against real builds —
# it matched all known failures and did not match an in-progress one.
resource "google_monitoring_notification_channel" "build_alerts" {
  count = local.serverless_enabled && var.build_alert_email != "" ? 1 : 0

  project      = var.gcp_project_id
  display_name = "vihi build alerts"
  type         = "email"

  labels = {
    email_address = var.build_alert_email
  }
}

resource "google_monitoring_alert_policy" "build_failed" {
  count = local.serverless_enabled && var.build_alert_email != "" ? 1 : 0

  project      = var.gcp_project_id
  display_name = "Cloud Build failed (vihi-app pipeline)"
  combiner     = "OR"

  documentation {
    content   = <<-EOT
      A Cloud Build run failed. Since the pipeline is build -> migrate ->
      deploy -> smoke, WHERE it failed tells you the blast radius:

      - assemble/build : nothing shipped.
      - migrate        : nothing shipped. The previous revision is still
                         serving. The schema may be partially applied —
                         check before retrying.
      - deploy         : migrations DID apply. The previous revision is still
                         serving code that predates them.
      - smoke          : the new revision IS live and failing. Roll back:
                         gcloud run services update-traffic vihi-app \
                           --region asia-southeast1 --to-revisions <prev>=100

      Logs: https://console.cloud.google.com/cloud-build/builds?project=${var.gcp_project_id}
    EOT
    mime_type = "text/markdown"
  }

  conditions {
    display_name = "build failure log entry"

    condition_matched_log {
      filter = join(" AND ", [
        "resource.type=\"build\"",
        "severity=ERROR",
        "operation.last=true",
      ])
    }
  }

  # Log-based alerts require a notification rate limit.
  alert_strategy {
    notification_rate_limit {
      period = "300s"
    }
    auto_close = "604800s"
  }

  notification_channels = [google_monitoring_notification_channel.build_alerts[0].id]
}
