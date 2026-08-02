variable "existing_project_id" {
  description = <<-EOT
    ID of the already-created Neon project (for example cool-forest-78656543).
    Not consumed by any resource -- Neon assigns project IDs -- it exists so the
    module can emit exact `terraform import` IDs and so the caller can assert
    which project this module is meant to adopt.
  EOT
  type        = string
  default     = ""
}

variable "project_display_name" {
  description = "Neon project name. Must match the existing project's name on import, otherwise the first plan proposes a rename."
  type        = string
  default     = "vihi-prod"
}

variable "org_id" {
  description = "Neon organisation ID that owns the project (for example org-old-leaf-49137888)."
  type        = string

  validation {
    condition     = length(trimspace(var.org_id)) > 0
    error_message = "org_id must not be empty."
  }
}

variable "region_id" {
  description = "Neon region. Colocated with Cloud Run asia-southeast1; Neon has no Mumbai region."
  type        = string
  default     = "aws-ap-southeast-1"
}

variable "pg_version" {
  description = "PostgreSQL major version."
  type        = number
  default     = 17
}

variable "history_retention_seconds" {
  description = "Point-in-time restore window. 21600s (6h) is the Neon free-tier default and what the live project uses."
  type        = number
  default     = 21600
}

variable "default_endpoint_settings" {
  description = <<-EOT
    Autoscaling/suspend settings for the default compute endpoint. Defaults
    mirror the live prod project (0.25 CU fixed, Neon's default suspend delay),
    which is exactly what scale-to-zero wants: `suspend_timeout_seconds = 0`
    means "use Neon's default" (5 minutes), NOT "never suspend" -- that would be
    -1 and would keep compute (and cost) alive forever.
  EOT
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

variable "branch_id" {
  description = <<-EOT
    Default branch ID (br-...). Optional: when empty the module reads it back
    from the project. Pin it when importing, because database/role import IDs
    are `projectID/branchID/name` and must be written by hand.
  EOT
  type        = string
  default     = ""
}

variable "owner_role_name" {
  description = "Role that owns every service database. Created implicitly with the project's default branch."
  type        = string
  default     = "neondb_owner"
}

variable "databases" {
  description = "Service databases to manage on the default branch."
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

  validation {
    condition     = length(distinct(var.databases)) == length(var.databases)
    error_message = "databases must not contain duplicates."
  }
}

variable "roles" {
  description = "Additional roles to create. Leave empty: the owner role already exists as part of the project's default branch."
  type        = list(string)
  default     = []
}
