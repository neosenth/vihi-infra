variable "project_id" {
  description = "Existing GCP project ID that will host localization resources."
  type        = string
}

variable "project_name" {
  description = "Human-readable project/application label value."
  type        = string
}

variable "environment" {
  description = "Environment name, for example dev or prod."
  type        = string
}

variable "gcp_region" {
  description = "Default GCP region for localization resources and bucket placement."
  type        = string
}

variable "labels" {
  description = "Additional labels applied to supported resources."
  type        = map(string)
  default     = {}
}

variable "enabled_services" {
  description = "Project services/APIs to enable for localization."
  type        = list(string)
  default = [
    "serviceusage.googleapis.com",
    "translate.googleapis.com",
    "speech.googleapis.com",
    "storage.googleapis.com",
    "secretmanager.googleapis.com",
    "iamcredentials.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
  ]
}

variable "speech_staging_bucket_name" {
  description = "Globally unique GCS bucket name for staging media passed to Speech-to-Text."
  type        = string
}

variable "glossary_bucket_name" {
  description = "Globally unique GCS bucket name for glossary assets."
  type        = string
}

variable "create_transcript_output_bucket" {
  description = "Whether to create a dedicated transcript output bucket."
  type        = bool
  default     = false
}

variable "transcript_output_bucket_name" {
  description = "Globally unique GCS bucket name for transcript output artifacts when enabled."
  type        = string
  default     = null
}

variable "speech_staging_retention_days" {
  description = "Lifecycle deletion age for staging media."
  type        = number
  default     = 7
}

variable "transcript_output_retention_days" {
  description = "Lifecycle deletion age for transcript artifacts."
  type        = number
  default     = 14
}

variable "server_service_account_id" {
  description = "Account ID for the localization server service account."
  type        = string
  default     = "localization-server"
}

variable "worker_service_account_id" {
  description = "Account ID for the localization worker service account."
  type        = string
  default     = "localization-worker"
}

variable "server_project_roles" {
  description = "Project IAM roles granted to the localization server service account."
  type        = list(string)
  default     = []
}

variable "worker_project_roles" {
  description = "Project IAM roles granted to the localization worker service account."
  type        = list(string)
  default = [
    "roles/cloudtranslate.user",
    "roles/speech.client",
  ]
}

variable "create_runtime_secret_containers" {
  description = "Whether to create Secret Manager secret containers for runtime credentials/bootstrap."
  type        = bool
  default     = true
}

variable "server_runtime_secret_name" {
  description = "Secret Manager secret name reserved for server runtime credentials/bootstrap values."
  type        = string
  default     = "localization-server-runtime-credentials"
}

variable "worker_runtime_secret_name" {
  description = "Secret Manager secret name reserved for worker runtime credentials/bootstrap values."
  type        = string
  default     = "localization-worker-runtime-credentials"
}

variable "create_runtime_service_account_keys" {
  description = "Whether to create service account keys for short-term runtime bootstrap outside GCP."
  type        = bool
  default     = false
}

variable "store_service_account_keys_in_runtime_secrets" {
  description = "Whether to store generated service account JSON credentials as secret versions in the runtime Secret Manager secrets."
  type        = bool
  default     = false
}

variable "service_account_key_private_key_type" {
  description = "Private key type for generated service account keys."
  type        = string
  default     = "TYPE_GOOGLE_CREDENTIALS_FILE"
}

variable "service_account_key_public_key_type" {
  description = "Public key type for generated service account keys."
  type        = string
  default     = "TYPE_X509_PEM_FILE"
}
