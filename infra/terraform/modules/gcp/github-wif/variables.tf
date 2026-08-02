variable "project_id" {
  description = "Existing GCP project ID hosting the workload identity pool and deployer service account."
  type        = string
}

variable "environment" {
  description = "Environment name, for example dev or prod."
  type        = string
  default     = "prod"
}

variable "github_org" {
  description = "GitHub organisation/user that owns the CI repositories."
  type        = string
  default     = "neosenth"

  validation {
    condition     = length(trimspace(var.github_org)) > 0
    error_message = "github_org must not be empty."
  }
}

variable "allowed_repositories" {
  description = <<-EOT
    Optional allowlist of `owner/repo` values permitted to impersonate the
    deployer SA. Empty (default) trusts every repository in `github_org`
    (the attribute condition still blocks all other orgs).
  EOT
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for r in var.allowed_repositories : length(split("/", r)) == 2])
    error_message = "allowed_repositories entries must be in owner/repo form."
  }
}

variable "pool_id" {
  description = "Workload identity pool ID. Pool IDs are soft-deleted for 30 days -- reusing a deleted ID fails, so bump the suffix if you ever recreate."
  type        = string
  default     = "github-actions"
}

variable "pool_display_name" {
  description = "Workload identity pool display name."
  type        = string
  default     = "GitHub Actions"
}

variable "provider_id" {
  description = "Workload identity pool provider ID."
  type        = string
  default     = "github"
}

variable "provider_display_name" {
  description = "Workload identity pool provider display name."
  type        = string
  default     = "GitHub OIDC"
}

variable "oidc_issuer_uri" {
  description = "GitHub Actions OIDC issuer."
  type        = string
  default     = "https://token.actions.githubusercontent.com"
}

variable "oidc_allowed_audiences" {
  description = "Allowed OIDC audiences. Empty uses the default audience (the full provider resource URL), which google-github-actions/auth sends automatically."
  type        = list(string)
  default     = []
}

variable "attribute_condition_override" {
  description = "Optional CEL expression replacing the default `assertion.repository_owner == '<github_org>'` condition. Setting this to a weaker expression widens who can assume the deployer SA."
  type        = string
  default     = null
}

variable "extra_attribute_mapping" {
  description = "Additional OIDC assertion -> Google attribute mappings."
  type        = map(string)
  default     = {}
}

variable "deployer_service_account_id" {
  description = "Account ID for the CI deployer service account."
  type        = string
  default     = "github-actions-deployer"
}

variable "deployer_project_roles" {
  description = "Project IAM roles granted to the CI deployer service account."
  type        = list(string)
  default = [
    # push packed images
    "roles/artifactregistry.writer",
    # `run deploy` the service and `run jobs execute` the migrate job
    "roles/run.developer",
    # `gcloud builds submit` — CI does not build on the runner, it hands the
    # workspace to Cloud Build. builds.editor alone is not enough: submit also
    # writes the source tarball to the gs://<project>_cloudbuild staging bucket
    # and needs serviceusage.services.use to consume the API.
    "roles/cloudbuild.builds.editor",
    "roles/serviceusage.serviceUsageConsumer",
    # storage.admin, not objectAdmin: `builds submit` stats the
    # gs://<project>_cloudbuild staging bucket before uploading, and
    # storage.buckets.get is a BUCKET permission that objectAdmin does not
    # carry. The symptom is a confusing "forbidden from accessing the bucket
    # ... or serviceusage.services.use" error that points at the wrong thing.
    "roles/storage.admin",
  ]
}

variable "grant_act_as_runtime_service_account" {
  description = "Grant the deployer roles/iam.serviceAccountUser on runtime_service_account_name. Must be a static boolean (the SA name is only known at apply time)."
  type        = bool
  default     = true
}

variable "runtime_service_account_name" {
  description = "Fully qualified name (projects/<p>/serviceAccounts/<email>) of the Cloud Run runtime SA the deployer must actAs. Required when grant_act_as_runtime_service_account is true."
  type        = string
  default     = ""
}
