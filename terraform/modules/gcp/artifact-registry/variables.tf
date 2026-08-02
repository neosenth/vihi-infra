variable "project_id" {
  description = "Existing GCP project ID that hosts the Artifact Registry repository."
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

variable "location" {
  description = "Artifact Registry location. Keep this colocated with Cloud Run to avoid cross-region image pull latency/egress."
  type        = string
  default     = "asia-southeast1"
}

variable "repository_id" {
  description = "Artifact Registry repository ID (the last path segment of the image host)."
  type        = string
  default     = "vihi"
}

variable "description" {
  description = "Repository description. Defaults to null so an imported repository (which has none) plans clean."
  type        = string
  default     = null
}

variable "apply_labels" {
  description = "When true, apply the standard vihi labels. Defaults to false so the imported repository plans clean."
  type        = bool
  default     = false
}

variable "labels" {
  description = "Additional labels merged into the standard label set when apply_labels is true."
  type        = map(string)
  default     = {}
}

variable "delete_untagged_after_days" {
  description = "When > 0, add a cleanup policy deleting untagged image versions older than N days. 0 disables the policy."
  type        = number
  default     = 0
}

variable "keep_recent_versions" {
  description = "When > 0, add a KEEP cleanup policy retaining the N most recent versions. 0 disables the policy."
  type        = number
  default     = 0
}
