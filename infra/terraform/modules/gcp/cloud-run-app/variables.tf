variable "project_id" {
  description = "Existing GCP project ID hosting the Cloud Run service."
  type        = string
}

variable "project_name" {
  description = "Human-readable project/application label value."
  type        = string
  default     = "vihi"
}

variable "environment" {
  description = "Environment name, for example dev or prod."
  type        = string
  default     = "prod"
}

variable "region" {
  description = "Cloud Run region. Keep colocated with Neon (aws-ap-southeast-1) -- DB round-trips dominate."
  type        = string
  default     = "asia-southeast1"
}

variable "labels" {
  description = "Additional labels merged into the standard label set."
  type        = map(string)
  default     = {}
}

########################################
# Image
########################################

variable "image" {
  description = <<-EOT
    Container image for the packed vihi-app (service AND migrate job).

    This is a PLACEHOLDER by default and is intentionally ignored after the
    first apply (`ignore_changes` on the container image): CI builds the image
    and `gcloud run deploy` moves the tag, so Terraform must never fight it.
    Terraform still needs a valid, existing image reference for the very first
    `apply` -- push one tag to Artifact Registry before bootstrapping.
  EOT
  type        = string
  default     = "asia-southeast1-docker.pkg.dev/vihi-prod/vihi/vihi-app:bootstrap"

  validation {
    condition     = length(trimspace(var.image)) > 0
    error_message = "image must not be empty."
  }
}

########################################
# Service shape (SERVERLESS_MIGRATION_PLAN.md Phase 3.2)
########################################

variable "service_name" {
  description = "Cloud Run service name."
  type        = string
  default     = "vihi-app"
}

variable "container_port" {
  description = "Port the packed container listens on (caddy front door)."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "CPU limit for the service container."
  type        = string
  default     = "2"
}

variable "memory" {
  description = "Memory limit for the service container."
  type        = string
  default     = "2Gi"
}

variable "min_instances" {
  description = "Minimum instances. MUST stay 0 -- min>0 means an always-on bill."
  type        = number
  default     = 0

  validation {
    condition     = var.min_instances >= 0
    error_message = "min_instances must be >= 0."
  }
}

variable "max_instances" {
  description = "Maximum instances. MUST stay 1 while nats/valkey live inside the container (single-writer assumption)."
  type        = number
  default     = 1

  validation {
    condition     = var.max_instances >= 1
    error_message = "max_instances must be >= 1."
  }
}

variable "concurrency" {
  description = "Max concurrent requests per instance."
  type        = number
  default     = 200
}

variable "request_timeout_seconds" {
  description = "Request timeout. 3600s is Cloud Run's max and caps the app's 1h streaming timeouts."
  type        = number
  default     = 3600

  validation {
    condition     = var.request_timeout_seconds > 0 && var.request_timeout_seconds <= 3600
    error_message = "request_timeout_seconds must be between 1 and 3600 (Cloud Run maximum)."
  }
}

variable "startup_cpu_boost" {
  description = "Extra CPU during container start -- materially reduces cold-start p95."
  type        = bool
  default     = true
}

variable "execution_environment" {
  description = "Cloud Run execution environment. gen2 is required for the full Linux syscall surface the packed image needs (nats/valkey/tmpfs)."
  type        = string
  default     = "EXECUTION_ENVIRONMENT_GEN2"

  validation {
    condition     = contains(["EXECUTION_ENVIRONMENT_GEN1", "EXECUTION_ENVIRONMENT_GEN2"], var.execution_environment)
    error_message = "execution_environment must be EXECUTION_ENVIRONMENT_GEN1 or EXECUTION_ENVIRONMENT_GEN2."
  }
}

variable "ingress" {
  description = "Cloud Run ingress setting."
  type        = string
  default     = "INGRESS_TRAFFIC_ALL"
}

variable "allow_unauthenticated" {
  description = "Grant allUsers roles/run.invoker. Required: the gateway (not Cloud Run IAM) is the auth boundary."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Cloud Run deletion protection. Kept false so the platform stays reproducible/destroyable from Terraform."
  type        = bool
  default     = false
}

########################################
# Health / probes
########################################

variable "enable_startup_probe" {
  description = "Attach an HTTP startup probe on health_check_path."
  type        = bool
  default     = true
}

variable "health_check_path" {
  description = "Path answered by caddy once the gateway is healthy."
  type        = string
  default     = "/healthz"
}

variable "startup_probe_initial_delay_seconds" {
  description = "Delay before the first startup probe."
  type        = number
  default     = 10
}

variable "startup_probe_period_seconds" {
  description = "Startup probe interval."
  type        = number
  default     = 10
}

variable "startup_probe_timeout_seconds" {
  description = "Startup probe per-attempt timeout."
  type        = number
  default     = 5
}

variable "startup_probe_failure_threshold" {
  description = "Startup probe failures tolerated. period * threshold is the total boot budget."
  type        = number
  default     = 24
}

########################################
# Environment
########################################

variable "env" {
  description = "Plain environment variables for the packed container (service and job)."
  type        = map(string)
  default     = {}
}

variable "job_env_overrides" {
  description = "Environment variables merged over `env` for the migrate job only (for example MODE=migrate, RUN_MIGRATIONS=true)."
  type        = map(string)
  default = {
    MODE           = "migrate"
    RUN_MIGRATIONS = "true"
  }
}

variable "secret_env" {
  description = <<-EOT
    Secret-backed environment variables: ENV_VAR_NAME => { secret = <secret id>,
    version = "latest" }. Applied to both the service and the migrate job. The
    runtime SA is granted secretAccessor on every referenced secret.
  EOT
  type = map(object({
    secret  = string
    version = optional(string, "latest")
  }))
  default = {}
}

variable "app_secret_ids" {
  description = <<-EOT
    Secret Manager secret CONTAINERS this module owns. Values/versions are never
    managed by Terraform -- they are written out-of-band. Listed secrets must
    already exist in prod and be imported (see envs/prod/README-IMPORTS.md).
  EOT
  type        = list(string)
  default     = []
}

variable "extra_accessible_secret_ids" {
  description = "Additional pre-existing secret IDs the runtime SA should be able to read (beyond app_secret_ids and secret_env)."
  type        = list(string)
  default     = []
}

variable "apply_secret_labels" {
  description = "Label the managed secrets. Defaults to false so imported secrets plan clean."
  type        = bool
  default     = false
}

########################################
# IAM
########################################

variable "runtime_service_account_id" {
  description = "Account ID for the Cloud Run runtime service account."
  type        = string
  default     = "vihi-app-runtime"
}

variable "project_roles" {
  description = "Project-level IAM roles for the runtime service account. Keep this minimal."
  type        = list(string)
  default     = ["roles/speech.client"]
}

variable "speech_staging_bucket_name" {
  description = "GCS bucket used to stage media for Speech-to-Text. Empty disables the grant."
  type        = string
  default     = ""
}

variable "glossary_bucket_name" {
  description = "GCS bucket holding translation glossaries (read-only grant). Empty disables the grant."
  type        = string
  default     = ""
}

########################################
# Migrate job
########################################

variable "enable_migrate_job" {
  description = "Create the vihi-migrate Cloud Run job."
  type        = bool
  default     = true
}

variable "migrate_job_name" {
  description = "Cloud Run job name."
  type        = string
  default     = "vihi-migrate"
}

variable "migrate_cpu" {
  description = "CPU limit for the migrate job."
  type        = string
  default     = "1"
}

variable "migrate_memory" {
  description = "Memory limit for the migrate job."
  type        = string
  default     = "1Gi"
}

variable "migrate_timeout_seconds" {
  description = "Migrate job task timeout."
  type        = number
  default     = 1800
}

variable "migrate_max_retries" {
  description = "Retries per migrate task. 0 keeps failures loud instead of half-applying twice."
  type        = number
  default     = 0
}

########################################
# Scheduler tick
########################################

variable "enable_tick_scheduler" {
  description = "Create the Cloud Scheduler tick job."
  type        = bool
  default     = true
}

variable "tick_job_name" {
  description = "Cloud Scheduler job name."
  type        = string
  default     = "vihi-app-tick"
}

variable "tick_url" {
  description = "Absolute URL the tick hits. Uses the public domain so it keeps working through Cloudflare."
  type        = string
  default     = "https://api.vihi.now/internal/tick"
}

variable "tick_schedule" {
  description = "Cron schedule for the tick. Every 10 minutes per plan Phase 3.3."
  type        = string
  default     = "*/10 * * * *"
}

variable "tick_time_zone" {
  description = "Time zone for the tick schedule."
  type        = string
  default     = "Etc/UTC"
}

variable "tick_attempt_deadline_seconds" {
  description = "How long Scheduler waits for the tick response. The handler holds the request ~20s on purpose."
  type        = number
  default     = 180
}

variable "tick_retry_count" {
  description = "Scheduler retries. A missed tick is harmless -- the next one is 10 minutes away."
  type        = number
  default     = 1
}

variable "tick_oidc_service_account_email" {
  description = "Optional: attach an OIDC token to the tick request. Empty (default) means a plain HTTPS GET -- see the tradeoff comment in main.tf."
  type        = string
  default     = ""
}

# Credentials that must exist as files rather than env vars (notification-service
# reads the FCM service-account JSON from disk). Keyed by volume name.
variable "secret_volumes" {
  description = "Secret Manager secrets mounted as files: volume_name => { secret, mount_path, file_name, version }."
  type = map(object({
    secret     = string
    mount_path = string
    file_name  = string
    version    = optional(string, "latest")
  }))
  default = {}
}
