variable "cloudflare_api_token" {
  description = "Cloudflare API token for Terraform provider"
  type        = string
  sensitive   = true
}

variable "aws_region" {
  description = "AWS region used for minimal video pipeline resources"
  type        = string
  default     = "ap-south-1"

  validation {
    condition     = length(trimspace(var.aws_region)) > 0
    error_message = "aws_region must not be empty."
  }
}

variable "enable_rekognition_face_match" {
  description = "When true, create AWS IAM runtime credentials for Rekognition face match."
  type        = bool
  default     = true
}

variable "aws_rekognition_face_match_create_access_key" {
  description = "When true, create a Terraform-managed access key for the Rekognition face match IAM user."
  type        = bool
  default     = true
}

variable "project_name" {
  description = "Project name used in tags and naming"
  type        = string
  default     = "vihi"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "cluster_name" {
  description = "GKE cluster name"
  type        = string
  default     = "vihi-k8s-prod"
}

variable "gcp_project_id" {
  description = "Existing GCP project ID for production GKE and localization resources."
  type        = string

  validation {
    condition     = length(trimspace(var.gcp_project_id)) > 0
    error_message = "gcp_project_id must not be empty."
  }
}

variable "gcp_region" {
  description = "Default GCP region for production GKE and localization resources."
  type        = string
  default     = "asia-south1"
}

variable "gke_zones" {
  description = "Zones used by the regional GKE worker node pool."
  type        = list(string)
  default     = ["asia-south1-a", "asia-south1-b"]

  validation {
    condition     = length(var.gke_zones) >= 2
    error_message = "gke_zones must include at least two zones for production."
  }
}

variable "gke_network_name" {
  description = "Dedicated GKE VPC name."
  type        = string
  default     = "vihi-gke-prod-net"
}

variable "gke_subnet_name" {
  description = "Dedicated GKE subnet name."
  type        = string
  default     = "vihi-gke-prod-subnet"
}

variable "gke_subnet_cidr" {
  description = "Primary subnet CIDR for GKE nodes."
  type        = string
  default     = "10.50.0.0/20"
}

variable "gke_pods_range_name" {
  description = "Secondary range name for GKE pod IPs."
  type        = string
  default     = "pods"
}

variable "gke_pods_cidr" {
  description = "Secondary CIDR range for GKE pod IPs."
  type        = string
  default     = "10.52.0.0/14"
}

variable "gke_services_range_name" {
  description = "Secondary range name for GKE service IPs."
  type        = string
  default     = "services"
}

variable "gke_services_cidr" {
  description = "Secondary CIDR range for GKE service IPs."
  type        = string
  default     = "10.56.0.0/20"
}

variable "gke_router_name" {
  description = "Cloud Router name for private GKE node egress."
  type        = string
  default     = "vihi-gke-prod-router"
}

variable "gke_nat_name" {
  description = "Cloud NAT name for private GKE node egress."
  type        = string
  default     = "vihi-gke-prod-nat"
}

variable "gke_master_ipv4_cidr_block" {
  description = "RFC1918 /28 CIDR block for the private GKE control plane."
  type        = string
  default     = "172.16.0.0/28"
}

variable "gke_master_authorized_cidr_blocks" {
  description = "CIDR blocks allowed to access the public GKE control-plane endpoint. Leave empty to disable CIDR allowlisting."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "gke_enable_private_endpoint" {
  description = "When true, expose only the private GKE control-plane endpoint."
  type        = bool
  default     = false
}

variable "gke_deletion_protection" {
  description = "GKE deletion protection flag."
  type        = bool
  default     = true
}

variable "gke_release_channel" {
  description = "GKE release channel."
  type        = string
  default     = "REGULAR"
}

variable "gke_maintenance_start_time" {
  description = "RFC3339 start time for the recurring GKE maintenance window. GKE requires enough recurring availability for auto-upgrades."
  type        = string
  default     = "2026-01-01T18:30:00Z"
}

variable "gke_maintenance_end_time" {
  description = "RFC3339 end time for the recurring GKE maintenance window. Must leave at least 4 contiguous hours per occurrence."
  type        = string
  default     = "2026-01-01T22:30:00Z"
}

variable "gke_maintenance_recurrence" {
  description = "RFC5545 recurrence for the GKE maintenance window. Daily 4-hour default satisfies GKE's 48h-per-32d requirement."
  type        = string
  default     = "FREQ=DAILY"
}

variable "gke_enabled_services" {
  description = "GCP services/APIs to enable for the GKE cluster foundation."
  type        = list(string)
  default = [
    "compute.googleapis.com",
    "container.googleapis.com",
    "iam.googleapis.com",
  ]
}

variable "gke_labels" {
  description = "Additional labels applied to supported GKE resources."
  type        = map(string)
  default     = {}
}

variable "gke_node_service_account_id" {
  description = "Account ID for the GKE node service account."
  type        = string
  default     = "gke-prod-nodes"
}

variable "gke_node_service_account_roles" {
  description = "Project IAM roles granted to the GKE node service account."
  type        = list(string)
  default = [
    "roles/container.defaultNodeServiceAccount",
  ]
}

variable "node_pool_name" {
  description = "Managed worker node pool name."
  type        = string
  default     = "workers"
}

variable "gke_node_machine_type" {
  description = "Machine type for worker nodes."
  type        = string
  default     = "e2-standard-4"
}

variable "gke_node_disk_type" {
  description = "Persistent disk type for worker nodes."
  type        = string
  default     = "pd-balanced"
}

variable "gke_node_disk_size_gb" {
  description = "Worker node boot disk size in GB."
  type        = number
  default     = 100
}

variable "gke_node_image_type" {
  description = "GKE node image type."
  type        = string
  default     = "COS_CONTAINERD"
}

variable "gke_node_count" {
  description = "Initial worker nodes per zone."
  type        = number
  default     = 1
}

variable "gke_node_min_count" {
  description = "Minimum total worker nodes across the regional node pool."
  type        = number
  default     = 1
}

variable "gke_node_max_count" {
  description = "Maximum total worker nodes across the regional node pool."
  type        = number
  default     = 3
}

variable "gke_node_tags" {
  description = "Network tags applied to worker nodes."
  type        = list(string)
  default     = ["vihi-gke-prod"]
}

variable "gke_node_enable_secure_boot" {
  description = "Enable secure boot for shielded GKE worker nodes."
  type        = bool
  default     = true
}

variable "gke_node_upgrade_max_surge" {
  description = "Maximum surge nodes during node pool upgrades."
  type        = number
  default     = 1
}

variable "gke_node_upgrade_max_unavailable" {
  description = "Maximum unavailable nodes during node pool upgrades."
  type        = number
  default     = 0
}

variable "enable_video_pipeline" {
  description = "Enable minimal cross-cloud video pipeline resources"
  type        = bool
  default     = true
}

variable "aws_video_staging_bucket_name" {
  description = "S3 bucket name for MediaConvert staging input/output"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.aws_video_staging_bucket_name)) > 0
    error_message = "aws_video_staging_bucket_name is required when enable_video_pipeline is true."
  }
}

variable "aws_mediaconvert_queue_name" {
  description = "MediaConvert queue name"
  type        = string
  default     = "vihi-video-prod-queue"
}

variable "aws_mediaconvert_queue_concurrent_jobs" {
  description = "Maximum concurrent jobs for the MediaConvert queue"
  type        = number
  default     = 5

  validation {
    condition     = var.aws_mediaconvert_queue_concurrent_jobs >= 1 && var.aws_mediaconvert_queue_concurrent_jobs <= 1000
    error_message = "aws_mediaconvert_queue_concurrent_jobs must be between 1 and 1000."
  }
}

variable "aws_mediaconvert_job_template_name" {
  description = "Optional MediaConvert job template name; defaults to <aws_video_lambda_name>-template."
  type        = string
  default     = ""
}

variable "aws_video_lambda_name" {
  description = "Lambda function name for the video orchestrator"
  type        = string
  default     = "vihi-video-orchestrator-prod"
}

variable "aws_video_lambda_artifact_bucket" {
  description = "S3 bucket that stores Lambda deployment artifact zip"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.aws_video_lambda_artifact_bucket)) > 0
    error_message = "aws_video_lambda_artifact_bucket is required when enable_video_pipeline is true."
  }
}

variable "aws_video_lambda_artifact_key" {
  description = "S3 object key for Lambda deployment artifact zip"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.aws_video_lambda_artifact_key)) > 0
    error_message = "aws_video_lambda_artifact_key is required when enable_video_pipeline is true."
  }
}

variable "aws_video_lambda_source_dir" {
  description = "Path to Lambda source directory used for automated artifact build"
  type        = string
  default     = "../../../lambda/vihi-video-orchestrator-lambda"

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.aws_video_lambda_source_dir)) > 0
    error_message = "aws_video_lambda_source_dir is required when enable_video_pipeline is true."
  }
}

variable "aws_video_lambda_build_command" {
  description = "Build command run in aws_video_lambda_source_dir to produce artifact"
  type        = string
  default     = "make zip"
}

variable "aws_video_lambda_artifact_filename" {
  description = "Artifact filename generated by build command"
  type        = string
  default     = "orchestrator.zip"
}

variable "aws_video_lambda_source_glob" {
  description = "Glob pattern of source files used to trigger artifact rebuilds"
  type        = string
  default     = "**/*"
}

variable "aws_video_lambda_handler" {
  description = "Lambda handler name"
  type        = string
  default     = "bootstrap"
}

variable "aws_video_lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "provided.al2023"
}

variable "aws_video_lambda_timeout_seconds" {
  description = "Lambda timeout in seconds"
  type        = number
  default     = 900
}

variable "aws_video_lambda_memory_mb" {
  description = "Lambda memory in MB"
  type        = number
  default     = 1024
}

variable "aws_video_lambda_reserved_concurrency" {
  description = "Reserved concurrency for Lambda"
  type        = number
  default     = null
  nullable    = true

  validation {
    condition     = var.aws_video_lambda_reserved_concurrency == null || var.aws_video_lambda_reserved_concurrency >= 0
    error_message = "aws_video_lambda_reserved_concurrency must be null or >= 0."
  }
}

variable "aws_video_lambda_environment" {
  description = "Additional Lambda environment variables"
  type        = map(string)
  default     = {}
}

variable "cloudflare_account_id" {
  description = "Cloudflare account ID"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.cloudflare_account_id)) > 0
    error_message = "cloudflare_account_id is required when enable_video_pipeline is true."
  }
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID for optional R2 custom domain"
  type        = string
  default     = ""
}

variable "cloudflare_r2_input_bucket_name" {
  description = "R2 bucket name for uploaded input videos"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.cloudflare_r2_input_bucket_name)) > 0
    error_message = "cloudflare_r2_input_bucket_name is required when enable_video_pipeline is true."
  }
}

variable "cloudflare_r2_final_bucket_name" {
  description = "R2 bucket name for final transcoded assets"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.cloudflare_r2_final_bucket_name)) > 0
    error_message = "cloudflare_r2_final_bucket_name is required when enable_video_pipeline is true."
  }
}

variable "cloudflare_r2_postgres_backup_bucket_name" {
  description = "R2 bucket name for PostgreSQL backups"
  type        = string
  default     = ""

  validation {
    condition     = length(trimspace(var.cloudflare_r2_postgres_backup_bucket_name)) > 0
    error_message = "cloudflare_r2_postgres_backup_bucket_name must not be empty."
  }
}

variable "cloudflare_r2_verification_artifacts_bucket_name" {
  description = "Private R2 bucket name for identity verification artifacts"
  type        = string
  default     = ""

  validation {
    condition     = length(trimspace(var.cloudflare_r2_verification_artifacts_bucket_name)) > 0
    error_message = "cloudflare_r2_verification_artifacts_bucket_name must not be empty."
  }
}

variable "cloudflare_queue_name" {
  description = "Primary Cloudflare queue name for R2 events"
  type        = string
  default     = "vihi-video-r2-events-prod"
}

variable "cloudflare_queue_dlq_name" {
  description = "Dead-letter queue name for video event failures"
  type        = string
  default     = "vihi-video-r2-events-dlq-prod"
}

variable "cloudflare_worker_script_name" {
  description = "Existing Cloudflare Worker script name that consumes the queue"
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.cloudflare_worker_script_name)) > 0
    error_message = "cloudflare_worker_script_name is required when enable_video_pipeline is true."
  }
}

variable "cloudflare_manage_worker_script" {
  description = "When true, Terraform manages the Cloudflare Worker queue-forwarder script."
  type        = bool
  default     = true
}

variable "cloudflare_worker_lambda_url" {
  description = "Optional override HTTPS endpoint that Worker calls to trigger Lambda orchestration when cloudflare_manage_worker_script is false."
  type        = string
  default     = ""
}

variable "cloudflare_worker_lambda_auth_token" {
  description = "Optional override bearer token used by Worker when calling Lambda endpoint when cloudflare_manage_worker_script is false."
  type        = string
  default     = ""
  sensitive   = true
}

variable "cloudflare_media_worker_script_name" {
  description = "Cloudflare Worker script name for media auth (e.g. vihi-media-worker-prod)."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.cloudflare_media_worker_script_name)) > 0
    error_message = "cloudflare_media_worker_script_name is required when enable_video_pipeline is true."
  }
}

variable "cloudflare_media_worker_route_pattern" {
  description = "Worker route pattern for media CDN (for example media.prod.vihi.neosenth.com/*)."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.cloudflare_media_worker_route_pattern)) > 0
    error_message = "cloudflare_media_worker_route_pattern is required when enable_video_pipeline is true."
  }
}

variable "cloudflare_media_worker_allowed_origins" {
  description = "Comma-separated CORS allowlist for the media worker."
  type        = string
  default     = "https://neosenth.com,https://*.neosenth.com"
}

variable "cloudflare_media_cdn_auth_secret" {
  description = "Shared secret used by media worker to validate JWT tokens."
  type        = string
  default     = ""
  sensitive   = true

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.cloudflare_media_cdn_auth_secret)) > 0
    error_message = "cloudflare_media_cdn_auth_secret is required when enable_video_pipeline is true."
  }
}

variable "cloudflare_media_worker_compatibility_date" {
  description = "Cloudflare media worker compatibility date."
  type        = string
  default     = "2026-01-01"
}

variable "enable_localization_gcp" {
  description = "Enable Google Cloud localization resources in this environment."
  type        = bool
  default     = false
}

variable "gcp_localization_labels" {
  description = "Additional labels applied to localization Google Cloud resources."
  type        = map(string)
  default     = {}
}

variable "gcp_localization_speech_staging_bucket_name" {
  description = "Globally unique GCS bucket name for Speech-to-Text media staging."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_localization_gcp || length(trimspace(var.gcp_localization_speech_staging_bucket_name)) > 0
    error_message = "gcp_localization_speech_staging_bucket_name is required when enable_localization_gcp is true."
  }
}

variable "gcp_localization_glossary_bucket_name" {
  description = "Globally unique GCS bucket name for glossary assets."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_localization_gcp || length(trimspace(var.gcp_localization_glossary_bucket_name)) > 0
    error_message = "gcp_localization_glossary_bucket_name is required when enable_localization_gcp is true."
  }
}

variable "gcp_localization_create_transcript_output_bucket" {
  description = "Whether to create a dedicated transcript output bucket."
  type        = bool
  default     = false
}

variable "gcp_localization_transcript_output_bucket_name" {
  description = "Globally unique GCS bucket name for transcript output artifacts."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_localization_gcp || !var.gcp_localization_create_transcript_output_bucket || length(trimspace(var.gcp_localization_transcript_output_bucket_name)) > 0
    error_message = "gcp_localization_transcript_output_bucket_name is required when gcp_localization_create_transcript_output_bucket is true."
  }
}

variable "gcp_localization_speech_staging_retention_days" {
  description = "Lifecycle deletion age for speech staging objects."
  type        = number
  default     = 7
}

variable "gcp_localization_transcript_output_retention_days" {
  description = "Lifecycle deletion age for transcript output objects."
  type        = number
  default     = 14
}

variable "gcp_localization_server_service_account_id" {
  description = "Account ID for the localization server service account."
  type        = string
  default     = "localization-server"
}

variable "gcp_localization_worker_service_account_id" {
  description = "Account ID for the localization worker service account."
  type        = string
  default     = "localization-worker"
}

variable "gcp_localization_server_project_roles" {
  description = "Project IAM roles granted to the localization server service account."
  type        = list(string)
  default     = []
}

variable "gcp_localization_worker_project_roles" {
  description = "Project IAM roles granted to the localization worker service account."
  type        = list(string)
  default = [
    "roles/cloudtranslate.user",
    "roles/speech.client",
  ]
}

variable "gcp_localization_create_runtime_secret_containers" {
  description = "Whether to create Secret Manager secret containers for runtime credentials/bootstrap."
  type        = bool
  default     = true
}

variable "gcp_localization_server_runtime_secret_name" {
  description = "Secret Manager secret name reserved for server runtime credentials/bootstrap values."
  type        = string
  default     = "localization-server-runtime-credentials"
}

variable "gcp_localization_worker_runtime_secret_name" {
  description = "Secret Manager secret name reserved for worker runtime credentials/bootstrap values."
  type        = string
  default     = "localization-worker-runtime-credentials"
}

variable "gcp_localization_create_runtime_service_account_keys" {
  description = "Whether to create service account keys for short-term runtime bootstrap outside GCP."
  type        = bool
  default     = false
}

variable "gcp_localization_store_service_account_keys_in_runtime_secrets" {
  description = "Whether to store generated service account JSON credentials as secret versions in the runtime Secret Manager secrets."
  type        = bool
  default     = false
}

variable "gcp_localization_service_account_key_private_key_type" {
  description = "Private key type for generated service account keys."
  type        = string
  default     = "TYPE_GOOGLE_CREDENTIALS_FILE"
}

variable "gcp_localization_service_account_key_public_key_type" {
  description = "Public key type for generated service account keys."
  type        = string
  default     = "TYPE_X509_PEM_FILE"
}

################################################################################
# Serverless platform (SERVERLESS_MIGRATION_PLAN.md Phase 3)
#
# GKE is gone. These variables describe the Cloud Run replacement: one packed
# container, scale-to-zero, Neon Postgres, keyless CI. The gke_* variables above
# are retained only because the localization/video modules and older state
# reference the shared project/region values.
################################################################################

variable "enable_serverless_platform" {
  description = "Master switch for the Cloud Run serverless platform (APIs, Artifact Registry, Cloud Run service/job, Scheduler, WIF, budgets)."
  type        = bool
  default     = true
}

variable "gcp_project_number" {
  description = "GCP project NUMBER (not ID). Billing budgets and workload identity principals are addressed by number."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_serverless_platform || can(regex("^[0-9]+$", trimspace(var.gcp_project_number)))
    error_message = "gcp_project_number must be the numeric project number when enable_serverless_platform is true."
  }
}

variable "gcp_serverless_region" {
  description = "Region for Cloud Run, Artifact Registry and Cloud Scheduler. Colocated with Neon aws-ap-southeast-1."
  type        = string
  default     = "asia-southeast1"
}

variable "gcp_serverless_services" {
  description = "GCP APIs enabled for the serverless platform."
  type        = list(string)
  default = [
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "secretmanager.googleapis.com",
    "cloudscheduler.googleapis.com",
    "iamcredentials.googleapis.com",
    "sts.googleapis.com",
    "billingbudgets.googleapis.com",
    "cloudbuild.googleapis.com",
  ]
}

# --- Cloud Build ---
# Images are built remotely by Cloud Build (see
# B-vihi-platform-ops/cloudrun/vihi-app/cloudbuild.yaml) rather than on a
# laptop: the packed image compiles ~17 Go services plus a Next.js app and two
# Python venvs, which is an emulated cross-build on arm64 hardware.
#
# Cloud Build runs as the Compute Engine default service account, which in
# projects created after mid-2024 is granted nothing by default. These are the
# minimum roles for "read the uploaded source, write logs, push the image".
variable "cloud_build_service_account" {
  description = "Service account Cloud Build runs as. Empty disables the grants below."
  type        = string
  default     = ""
}

variable "cloud_build_roles" {
  description = "Project roles granted to the Cloud Build service account."
  type        = list(string)
  default = [
    "roles/storage.objectViewer",
    "roles/logging.logWriter",
    "roles/artifactregistry.writer",
    # Cloud Build does not just build: it also runs the migrate job, deploys the
    # service and smokes it, so that CI does not sit blocking on a remote build
    # it is only watching. run.developer covers `run jobs update/execute` and
    # `run deploy`.
    "roles/run.developer",
  ]
}

# --- Artifact Registry ---

variable "gcp_artifact_registry_repository_id" {
  description = "Artifact Registry docker repository ID holding the packed vihi-app image."
  type        = string
  default     = "vihi"
}

variable "gcp_artifact_registry_description" {
  description = "Artifact Registry repository description. Must match the live repository's description or the first plan after import proposes clearing it."
  type        = string
  default     = "ViHi Cloud Run packed images"
}

variable "gcp_artifact_registry_delete_untagged_after_days" {
  description = "When > 0, expire untagged image versions after N days. 0 keeps the imported repository policy-free."
  type        = number
  default     = 0
}

variable "gcp_artifact_registry_keep_recent_versions" {
  description = "When > 0, always keep the N most recent image versions. 0 disables the KEEP policy."
  type        = number
  default     = 0
}

# --- Cloud Run ---

variable "cloud_run_service_name" {
  description = "Cloud Run service name for the packed application."
  type        = string
  default     = "vihi-app"
}

variable "cloud_run_image" {
  description = <<-EOT
    Image reference used to CREATE the service/job. Ignored on subsequent plans
    (CI owns the tag via `gcloud run deploy`). Must point at an image that
    actually exists before the first apply.
  EOT
  type        = string
  default     = "asia-southeast1-docker.pkg.dev/vihi-prod/vihi/vihi-app:bootstrap"
}

variable "cloud_run_container_port" {
  description = "Port the packed container listens on."
  type        = number
  default     = 8080
}

variable "cloud_run_cpu" {
  description = "Cloud Run CPU limit."
  type        = string
  default     = "2"
}

variable "cloud_run_memory" {
  description = "Cloud Run memory limit."
  type        = string
  default     = "2Gi"
}

variable "cloud_run_min_instances" {
  description = "Minimum Cloud Run instances. Keep 0 -- anything else is an always-on bill."
  type        = number
  default     = 0
}

variable "cloud_run_max_instances" {
  description = "Maximum Cloud Run instances. Keep 1 while nats/valkey run inside the container."
  type        = number
  default     = 1
}

variable "cloud_run_concurrency" {
  description = "Max concurrent requests per instance."
  type        = number
  default     = 200
}

variable "cloud_run_request_timeout_seconds" {
  description = "Cloud Run request timeout (max 3600). Caps the app's 1h streaming timeouts."
  type        = number
  default     = 3600
}

variable "cloud_run_startup_cpu_boost" {
  description = "Enable startup CPU boost to cut cold-start latency."
  type        = bool
  default     = true
}

variable "cloud_run_health_check_path" {
  description = "Startup probe path answered by caddy once the gateway is healthy."
  type        = string
  default     = "/healthz"
}

variable "cloud_run_env" {
  description = <<-EOT
    Extra plain environment variables for the packed container, merged over the
    baseline computed in main.tf. This is where SERVICE_URL_* localhost routing,
    per-service DB pool sizes and feature flags go. NEVER put secrets here --
    tfvars is gitignored but env vars are visible in the Cloud Run console and
    in Terraform state.
  EOT
  type        = map(string)
  default     = {}
}

variable "cloud_run_secret_env_defaults" {
  description = "Secret Manager secret IDs exposed to the container under their own name (ENV name == secret ID)."
  type        = list(string)
  default = [
    "SERVICE_JWT_SECRET",
    "MEDIA_CDN_AUTH_SECRET",
  ]
}

variable "cloud_run_secret_env" {
  description = "Additional secret-backed env vars where the env name differs from the secret ID: ENV_NAME => { secret, version }."
  type = map(object({
    secret  = string
    version = optional(string, "latest")
  }))
  default = {}
}

variable "cloud_run_managed_secret_ids" {
  description = <<-EOT
    Secret Manager secret CONTAINERS Terraform owns. Versions/values are never
    managed here. The two prod secrets already exist and must be imported before
    the first apply -- see README-IMPORTS.md. Add provider keys (Gemini, AWS,
    2Factor, SMTP, R2) to this list as they are created.
  EOT
  type        = list(string)
  default = [
    "SERVICE_JWT_SECRET",
    "MEDIA_CDN_AUTH_SECRET",
  ]
}

variable "cloud_run_extra_accessible_secret_ids" {
  description = "Pre-existing secrets the runtime SA may read but Terraform does not own."
  type        = list(string)
  default     = []
}

variable "cloud_run_runtime_service_account_id" {
  description = "Account ID for the Cloud Run runtime service account."
  type        = string
  default     = "vihi-app-runtime"
}

variable "cloud_run_runtime_project_roles" {
  description = <<-EOT
    Project IAM roles for the Cloud Run runtime SA. Kept deliberately small
    (plan 3.1: "Secret Manager accessor, Speech API + staging bucket RW, nothing
    else"). cloudtranslate.user is included because the packed image also runs
    localization-service, which calls the Translation API; logWriter lets the app
    write structured logs through the Logging API.
  EOT
  type        = list(string)
  default = [
    "roles/speech.client",
    "roles/cloudtranslate.user",
    "roles/logging.logWriter",
  ]
}

variable "cloud_run_enable_migrate_job" {
  description = "Create the vihi-migrate Cloud Run job (same image, MODE=migrate)."
  type        = bool
  default     = true
}

variable "cloud_run_migrate_job_name" {
  description = "Cloud Run migrate job name."
  type        = string
  default     = "vihi-migrate"
}

variable "cloud_run_enable_tick_scheduler" {
  description = <<-EOT
    Create the Cloud Scheduler tick that wakes CPU-throttled background workers.

    OFF by default, deliberately. The tick worked -- it gave the in-process
    outbox drain, NATS consumers and hold-expiry sweeps a CPU window under
    request billing -- but it also kept the container alive around the clock,
    which kept those pollers querying, which stopped Neon's compute from ever
    suspending: 0.25 CU x 24h = 180 CU-hr/month against a 100 CU-hr free tier,
    exhausted in ~17 days.

    With it off, the container sleeps ~15 min after the last request and Neon
    suspends ~5 min later, so idle really is idle on both sides. The trade is a
    ~3-5s cold start for the first visitor after a quiet spell, and background
    work only running when there is traffic -- which is sound, because the
    events it drains are created BY user traffic in the first place.

    The /internal/tick endpoint still exists and can be curled by hand to force
    a drain.
  EOT
  type        = bool
  default     = false
}

variable "cloud_run_tick_url" {
  description = "URL hit by the Cloud Scheduler tick."
  type        = string
  default     = "https://api.vihi.now/internal/tick"
}

variable "cloud_run_tick_schedule" {
  description = "Cron schedule for the tick. Shorten if event lag becomes annoying; every minute is still cheap but not free."
  type        = string
  default     = "*/10 * * * *"
}

# --- GitHub Actions Workload Identity Federation ---

variable "enable_github_wif" {
  description = "Create the GitHub Actions workload identity pool/provider and CI deployer service account."
  type        = bool
  default     = true
}

variable "github_org" {
  description = "GitHub organisation whose Actions workflows may deploy."
  type        = string
  default     = "neosenth"
}

variable "github_wif_allowed_repositories" {
  description = "Optional owner/repo allowlist. Empty trusts every repository in github_org."
  type        = list(string)
  default     = []
}

# --- Billing budgets ---

variable "enable_billing_budgets" {
  description = "Manage the Cloud Billing budgets."
  type        = bool
  default     = true
}

variable "gcp_billing_account_id" {
  description = "Cloud Billing account ID owning the budgets (INR-denominated)."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_billing_budgets || length(trimspace(var.gcp_billing_account_id)) > 0
    error_message = "gcp_billing_account_id is required when enable_billing_budgets is true."
  }
}

variable "gcp_billing_budgets" {
  description = "Budgets to manage. `units` is whole rupees."
  type = list(object({
    key                = string
    display_name       = string
    units              = string
    currency_code      = optional(string)
    threshold_percents = optional(list(number))
  }))
  default = [
    {
      key          = "low"
      display_name = "vihi-prod ₹900 alert"
      units        = "900"
    },
    {
      key          = "high"
      display_name = "vihi-prod ₹2200 alert"
      units        = "2200"
    },
  ]
}

# --- Neon Postgres ---

variable "enable_neon" {
  description = "Manage the Neon project/databases with Terraform. Also requires a non-empty neon_api_key."
  type        = bool
  default     = true
}

variable "neon_api_key" {
  description = <<-EOT
    Neon ORG API key (console -> org settings -> API keys). Sensitive: keep it in
    the gitignored terraform.tfvars only. When empty the Neon module is skipped
    entirely so the rest of the stack still plans.
  EOT
  type        = string
  default     = ""
  sensitive   = true
}

variable "neon_project_id" {
  description = "Existing Neon project ID (used for import instructions and as an assertion of which project this config adopts)."
  type        = string
  default     = ""
}

variable "neon_project_display_name" {
  description = "Neon project name. Must match the live project's name or the first plan proposes a rename."
  type        = string
  default     = "vihi-prod"
}

variable "neon_org_id" {
  description = "Neon organisation ID that owns the project."
  type        = string
  default     = ""
}

variable "neon_region_id" {
  description = "Neon region ID."
  type        = string
  default     = "aws-ap-southeast-1"
}

variable "neon_pg_version" {
  description = "PostgreSQL major version on Neon."
  type        = number
  default     = 17
}

variable "neon_history_retention_seconds" {
  description = "Neon point-in-time restore window. 21600s (6h) matches the live free-tier project."
  type        = number
  default     = 21600
}

variable "neon_default_endpoint_settings" {
  description = "Autoscaling/suspend settings for the Neon default compute endpoint. suspend_timeout_seconds = 0 means Neon's default (5 min) scale-to-zero delay."
  type = object({
    autoscaling_limit_min_cu = optional(number)
    autoscaling_limit_max_cu = optional(number)
    suspend_timeout_seconds  = optional(number)
  })
  default = {
    autoscaling_limit_min_cu = 0.25
    autoscaling_limit_max_cu = 0.25
    suspend_timeout_seconds  = 0
  }
}

variable "neon_branch_id" {
  description = "Default branch ID (br-...). Required to import the databases; leave empty on a from-scratch create."
  type        = string
  default     = ""
}

variable "neon_owner_role_name" {
  description = "Role owning every service database."
  type        = string
  default     = "neondb_owner"
}

variable "neon_databases" {
  description = "The 15 service databases."
  type        = list(string)
  default = [
    "vihi_user_db",
    "vihi_admin_db",
    "vihi_web_db",
    "vihi_video_db",
    "vihi_interaction_db",
    "vihi_chat_db",
    "vihi_content_db",
    "vihi_feed_db",
    "vihi_feed_ml_db",
    "vihi_notification_db",
    "vihi_share_link_db",
    "vihi_booking_db",
    "vihi_ai_db",
    "vihi_localization_db",
    "vihi_verification_db",
  ]
}

variable "neon_roles" {
  description = "Extra Neon roles beyond the implicit default-branch owner role. Normally empty."
  type        = list(string)
  default     = []
}

variable "neon_db_host_pooled" {
  description = <<-EOT
    Fallback Neon POOLED host for DB_HOST when the Neon module is disabled (no
    API key). Looks like ep-xxx-pooler.ap-southeast-1.aws.neon.tech.
  EOT
  type        = string
  default     = ""
}

variable "cloud_run_secret_volumes" {
  description = "Secret Manager secrets mounted as files in the packed container."
  type = map(object({
    secret     = string
    mount_path = string
    file_name  = string
    version    = optional(string, "latest")
  }))
  default = {
    fcm-credentials = {
      secret     = "vihi-fcm-credentials"
      mount_path = "/etc/notification-service"
      file_name  = "fcm-credentials.json"
    }
  }
}

variable "enable_app_domain_mappings" {
  description = "Map the custom domains onto Cloud Run. Requires `gcloud domains verify` to have been completed for the zone."
  type        = bool
  default     = false
}

variable "app_domains" {
  description = "Hostnames served by the packed Cloud Run app."
  type        = list(string)
  default     = ["api.vihi.now", "vihi.now", "admin.vihi.now"]
}

variable "build_alert_email" {
  description = "Address notified when a Cloud Build run fails. Empty disables the alert."
  type        = string
  default     = ""
}
