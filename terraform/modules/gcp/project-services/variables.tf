variable "project_id" {
  description = "Existing GCP project ID whose services/APIs are enabled."
  type        = string

  validation {
    condition     = length(trimspace(var.project_id)) > 0
    error_message = "project_id must not be empty."
  }
}

variable "services" {
  description = "GCP services/APIs required by the Cloud Run serverless platform."
  type        = list(string)
  default = [
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "secretmanager.googleapis.com",
    "cloudscheduler.googleapis.com",
    "iamcredentials.googleapis.com",
    "sts.googleapis.com",
    "billingbudgets.googleapis.com",
  ]

  validation {
    condition     = length(var.services) > 0
    error_message = "services must not be empty."
  }
}
