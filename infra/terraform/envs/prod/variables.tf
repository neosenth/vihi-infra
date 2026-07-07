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
