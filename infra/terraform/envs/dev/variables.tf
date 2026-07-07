variable "hcloud_token" {
  description = "Hetzner Cloud API token"
  type        = string
  sensitive   = true
}

variable "hcloud_create_microos_snapshots" {
  description = "When true, bootstrap required kube-hetzner MicroOS snapshots using packer local-exec."
  type        = bool
  default     = true
}

variable "hcloud_enable_cluster" {
  description = "When true, create kube-hetzner cluster resources. Set false during snapshot bootstrap phase."
  type        = bool
  default     = true
}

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
  default     = "dev"
}

variable "cluster_name" {
  description = "Hetzner Kubernetes cluster name prefix"
  type        = string
  default     = "vihi-k8s-dev"
}

variable "hcloud_location" {
  description = "Hetzner location for servers"
  type        = string
  default     = "fsn1"
}

variable "hcloud_control_plane_server_type" {
  description = "Server type for control-plane node"
  type        = string
  default     = "cx32"
}

variable "hcloud_worker_server_type" {
  description = "Server type for worker nodes"
  type        = string
  default     = "cx32"
}

variable "hcloud_control_plane_count" {
  description = "Control-plane node count"
  type        = number
  default     = 1

  validation {
    condition     = var.hcloud_control_plane_count == 1
    error_message = "hcloud_control_plane_count must be 1 for this bootstrap."
  }
}

variable "hcloud_worker_count" {
  description = "Worker node count"
  type        = number
  default     = 2

  validation {
    condition     = var.hcloud_worker_count >= 1
    error_message = "hcloud_worker_count must be >= 1."
  }
}

variable "hcloud_ssh_public_key" {
  description = "SSH public key contents to register in Hetzner (leave empty to load from hcloud_ssh_public_key_file)"
  type        = string
  default     = ""
}

variable "hcloud_ssh_public_key_file" {
  description = "Public key filename relative to envs/dev (used when hcloud_ssh_public_key is empty)"
  type        = string
  default     = "hcloud-ssh-key.pub"
}

variable "hcloud_ssh_private_key" {
  description = "SSH private key contents for kube-hetzner module (leave empty to load from hcloud_ssh_private_key_file)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "hcloud_ssh_private_key_file" {
  description = "Private key filename relative to envs/dev (used when hcloud_ssh_private_key is empty)"
  type        = string
  default     = "hcloud-ssh-key"
}

variable "hcloud_k3s_cluster_token" {
  description = "Deprecated: custom cloud-init token (unused when using kube-hetzner)."
  type        = string
  default     = ""
  sensitive   = true
}

variable "hcloud_k3s_version" {
  description = "Deprecated: custom cloud-init K3s version override (unused when using kube-hetzner)."
  type        = string
  default     = ""
}

variable "hcloud_network_region" {
  description = "Hetzner network region for kube-hetzner"
  type        = string
  default     = "eu-central"
}

variable "hcloud_automatically_upgrade_k3s" {
  description = "Automatically upgrade K3s via kube-hetzner"
  type        = bool
  default     = false
}

variable "hcloud_automatically_upgrade_os" {
  description = "Automatically upgrade OS via kube-hetzner"
  type        = bool
  default     = false
}

variable "hcloud_kured_version" {
  description = "kured version pin for kube-hetzner"
  type        = string
  default     = "1.15.1"
}

variable "hcloud_cni_plugin" {
  description = "CNI plugin for kube-hetzner cluster"
  type        = string
  default     = "flannel"
}

variable "hcloud_disable_kube_proxy" {
  description = "Disable kube-proxy for kube-hetzner cluster"
  type        = bool
  default     = false
}

variable "hcloud_ingress_controller" {
  description = "Ingress controller mode for kube-hetzner"
  type        = string
  default     = "none"
}

variable "hcloud_enable_longhorn" {
  description = "Enable Longhorn in kube-hetzner"
  type        = bool
  default     = false
}

variable "hcloud_restrict_outbound_traffic" {
  description = "Restrict outbound traffic from cluster nodes via the Hetzner firewall."
  type        = bool
  default     = true
}

variable "hcloud_firewall_ssh_source" {
  description = "Allowed source CIDRs for SSH access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "hcloud_firewall_kube_api_source" {
  description = "Allowed source CIDRs for Kubernetes API"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "hcloud_extra_firewall_rules" {
  description = "Additional firewall rules passed to kube-hetzner"
  type        = any
  default = [
    {
      description     = "Allow private east-west TCP traffic"
      direction       = "in"
      protocol        = "tcp"
      port            = "any"
      source_ips      = ["10.0.0.0/8"]
      destination_ips = []
    },
    {
      description     = "Allow private east-west UDP traffic"
      direction       = "in"
      protocol        = "udp"
      port            = "any"
      source_ips      = ["10.0.0.0/8"]
      destination_ips = []
    },
    {
      description     = "Allow private east-west ICMP traffic"
      direction       = "in"
      protocol        = "icmp"
      port            = ""
      source_ips      = ["10.0.0.0/8"]
      destination_ips = []
    },
  ]
}

variable "hcloud_hetzner_ccm_version" {
  description = "Pinned Hetzner Cloud Controller Manager version for kube-hetzner."
  type        = string
  default     = "v1.30.1"
}

variable "hcloud_hetzner_csi_version" {
  description = "Pinned Hetzner CSI driver version for kube-hetzner."
  type        = string
  default     = "v2.20.0"
}

variable "hcloud_postinstall_exec" {
  description = "Commands to run after k3s install on dev nodes."
  type        = list(string)
  default = [
    "printf '%s\\n' 'net.ipv6.conf.all.disable_ipv6 = 1' 'net.ipv6.conf.default.disable_ipv6 = 1' >/etc/sysctl.d/99-vihi-disable-ipv6.conf && sysctl --system",
  ]
}

variable "hcloud_network_cidr" {
  description = "Deprecated: custom cloud-init network CIDR (unused when using kube-hetzner)."
  type        = string
  default     = "10.40.0.0/16"
}

variable "hcloud_subnet_cidr" {
  description = "Deprecated: custom cloud-init subnet CIDR (unused when using kube-hetzner)."
  type        = string
  default     = "10.40.1.0/24"
}

variable "hcloud_control_plane_private_ip" {
  description = "Deprecated: custom cloud-init control-plane IP (unused when using kube-hetzner)."
  type        = string
  default     = "10.40.1.10"
}

variable "hcloud_worker_private_ip_start" {
  description = "Deprecated: custom cloud-init worker IP offset (unused when using kube-hetzner)."
  type        = number
  default     = 20
}

variable "hcloud_image" {
  description = "Deprecated: custom cloud-init image slug (unused when using kube-hetzner)."
  type        = string
  default     = "ubuntu-24.04"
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
  default     = "vihi-video-dev-queue"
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
  default     = "vihi-video-orchestrator-dev"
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
  default     = "vihi-video-r2-events-dev"
}

variable "cloudflare_queue_dlq_name" {
  description = "Dead-letter queue name for video event failures"
  type        = string
  default     = "vihi-video-r2-events-dlq-dev"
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
  description = "Cloudflare Worker script name for media auth (e.g. vihi-media-worker-dev)."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_video_pipeline || length(trimspace(var.cloudflare_media_worker_script_name)) > 0
    error_message = "cloudflare_media_worker_script_name is required when enable_video_pipeline is true."
  }
}

variable "cloudflare_media_worker_route_pattern" {
  description = "Worker route pattern for media CDN (for example media.dev.vihi.neosenth.com/*)."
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

variable "gcp_project_id" {
  description = "Existing GCP project ID for localization resources."
  type        = string
  default     = ""

  validation {
    condition     = !var.enable_localization_gcp || length(trimspace(var.gcp_project_id)) > 0
    error_message = "gcp_project_id is required when enable_localization_gcp is true."
  }
}

variable "gcp_region" {
  description = "Default region for localization-related Google Cloud resources."
  type        = string
  default     = "asia-south1"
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
