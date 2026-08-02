terraform {
  required_providers {
    # There is NO first-party `neondatabase/neon` provider on the registry
    # (verified 2026-08-02). Neon's own docs point at the community provider
    # `kislerdm/neon`, which Neon sponsors but explicitly does not support:
    # https://neon.com/docs/reference/terraform
    # It moves fast (v0.15.0 released 2026-08-01), hence the wide constraint --
    # .terraform.lock.hcl is what actually pins it.
    neon = {
      source  = "kislerdm/neon"
      version = ">= 0.13.0, < 1.0.0"
    }
  }
}

locals {
  # Databases/roles hang off the default branch. On a fresh create we read the
  # branch ID back from the project; for the imported prod project the caller
  # can pin it explicitly (needed to write the database import IDs, which are
  # projectID/branchID/name).
  branch_id = length(trimspace(var.branch_id)) > 0 ? var.branch_id : neon_project.this.default_branch_id

  databases = toset(var.databases)
  roles     = toset(var.roles)

  # Import helper: the exact `terraform import` IDs for everything in here, so
  # importing the hand-made prod project is copy/paste rather than archaeology.
  import_project_id = length(trimspace(var.existing_project_id)) > 0 ? var.existing_project_id : "<PROJECT_ID>"
  import_branch_id  = length(trimspace(var.branch_id)) > 0 ? var.branch_id : "<DEFAULT_BRANCH_ID>"
}

resource "neon_project" "this" {
  name       = var.project_display_name
  org_id     = var.org_id
  region_id  = var.region_id
  pg_version = var.pg_version

  history_retention_seconds = var.history_retention_seconds

  dynamic "default_endpoint_settings" {
    for_each = var.default_endpoint_settings == null ? [] : [var.default_endpoint_settings]

    content {
      autoscaling_limit_min_cu = default_endpoint_settings.value.autoscaling_limit_min_cu
      autoscaling_limit_max_cu = default_endpoint_settings.value.autoscaling_limit_max_cu
      # Scale-to-zero is the entire point: idle Neon compute must cost nothing.
      suspend_timeout_seconds = default_endpoint_settings.value.suspend_timeout_seconds
    }
  }

  lifecycle {
    # region_id / pg_version / org_id cannot be changed in place -- a drift here
    # would silently propose destroying the production database.
    prevent_destroy = true

    ignore_changes = [
      region_id,
      pg_version,
      org_id,
    ]
  }
}

# The 15 service databases. Every vihi service owns exactly one.
#
# GAP (provider limitation): Postgres EXTENSIONS (vector, postgis, pg_trgm,
# pgcrypto, uuid-ossp) are not modelled by any Neon Terraform provider -- they
# are per-database SQL objects, not Neon control-plane objects. They are applied
# by the service migrations / the `vihi-migrate` Cloud Run job, and were already
# enabled by hand on 2026-08-02. Terraform therefore guarantees the databases
# EXIST but not their extension set.
resource "neon_database" "this" {
  for_each = local.databases

  project_id = neon_project.this.id
  branch_id  = local.branch_id
  name       = each.value
  owner_name = var.owner_role_name

  lifecycle {
    prevent_destroy = true
  }
}

# Extra roles beyond the default-branch owner role.
#
# GAP: the owner role (var.owner_role_name) is created implicitly BY
# `neon_project` together with the default branch, so it must NOT also be
# declared as a `neon_role` -- that would be two resources owning one object.
# Leave `roles` empty unless you genuinely need additional logins.
resource "neon_role" "this" {
  for_each = local.roles

  project_id = neon_project.this.id
  branch_id  = local.branch_id
  name       = each.value
}
