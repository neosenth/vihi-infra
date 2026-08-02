locals {
  common_labels = merge(
    {
      env        = lower(var.environment)
      project    = lower(replace(var.project_name, "_", "-"))
      managed_by = "terraform"
      stack      = "serverless"
    },
    var.labels,
  )
}

# Docker repository that holds the packed `vihi-app` image.
# The repository already exists in prod (created by hand on 2026-08-02) and is
# IMPORTED -- see envs/prod/README-IMPORTS.md. Image pushes happen in CI, never
# from Terraform.
resource "google_artifact_registry_repository" "this" {
  project       = var.project_id
  location      = var.location
  repository_id = var.repository_id
  format        = "DOCKER"
  description   = var.description
  labels        = var.apply_labels ? local.common_labels : {}

  # Optional janitorial policy: keeps the repo (and therefore storage cost) flat
  # by expiring untagged layers. Off by default so the imported repo plans clean.
  dynamic "cleanup_policies" {
    for_each = var.delete_untagged_after_days > 0 ? [1] : []

    content {
      id     = "delete-untagged"
      action = "DELETE"
      condition {
        tag_state  = "UNTAGGED"
        older_than = "${var.delete_untagged_after_days * 24}h"
      }
    }
  }

  dynamic "cleanup_policies" {
    for_each = var.keep_recent_versions > 0 ? [1] : []

    content {
      id     = "keep-recent"
      action = "KEEP"
      most_recent_versions {
        keep_count = var.keep_recent_versions
      }
    }
  }
}
