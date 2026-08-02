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

  runtime_member = "serviceAccount:${google_service_account.runtime.email}"

  app_secret_ids = toset(var.app_secret_ids)

  # Every secret the container reads must be accessible by the runtime SA. This
  # is the union of the secrets this module creates and any pre-existing secret
  # referenced through `secret_env` / `extra_accessible_secret_ids`.
  accessible_secret_ids = toset(concat(
    var.app_secret_ids,
    [for k, v in var.secret_env : v.secret],
    var.extra_accessible_secret_ids,
  ))

  project_roles = toset(var.project_roles)

  # The migrate job runs the same image with MODE=migrate and migrations ON.
  # Runtime keeps RUN_MIGRATIONS=false so cold starts stay fast (plan 1.5).
  job_env = merge(var.env, var.job_env_overrides)
}

########################################
# Runtime identity
########################################

resource "google_service_account" "runtime" {
  project      = var.project_id
  account_id   = var.runtime_service_account_id
  display_name = "Cloud Run runtime -- ${var.service_name} (${var.environment})"
  description  = "Runtime identity for the packed vihi-app Cloud Run service and the vihi-migrate job."
}

resource "google_project_iam_member" "runtime_project_roles" {
  for_each = local.project_roles

  project = var.project_id
  role    = each.value
  member  = local.runtime_member
}

########################################
# Application secrets (containers only -- versions are NEVER managed here)
########################################

# The secret VALUES are out-of-band: they are written straight into Secret
# Manager (rotation, `gcloud secrets versions add`) and deliberately never touch
# Terraform state or tfvars. Terraform owns the secret *container* only, so the
# platform is reproducible from zero without leaking anything.
resource "google_secret_manager_secret" "app" {
  for_each = local.app_secret_ids

  project   = var.project_id
  secret_id = each.value
  labels    = var.apply_secret_labels ? local.common_labels : {}

  replication {
    auto {}
  }

  lifecycle {
    # A destroy here would delete every version of a live credential.
    prevent_destroy = true
  }
}

resource "google_secret_manager_secret_iam_member" "runtime_accessor" {
  for_each = local.accessible_secret_ids

  project   = var.project_id
  secret_id = each.value
  role      = "roles/secretmanager.secretAccessor"
  member    = local.runtime_member

  depends_on = [google_secret_manager_secret.app]
}

########################################
# Localization (Speech-to-Text) staging bucket access
########################################

# The packed image runs localization-service + its worker, which stage media in
# GCS before calling Speech-to-Text. Bucket is owned by
# modules/gcp/localization-foundation and passed in by name.
resource "google_storage_bucket_iam_member" "runtime_speech_staging" {
  count = length(trimspace(var.speech_staging_bucket_name)) > 0 ? 1 : 0

  bucket = var.speech_staging_bucket_name
  role   = "roles/storage.objectAdmin"
  member = local.runtime_member
}

resource "google_storage_bucket_iam_member" "runtime_glossary" {
  count = length(trimspace(var.glossary_bucket_name)) > 0 ? 1 : 0

  bucket = var.glossary_bucket_name
  role   = "roles/storage.objectViewer"
  member = local.runtime_member
}

########################################
# Cloud Run service: the packed vihi-app
########################################

resource "google_cloud_run_v2_service" "app" {
  project             = var.project_id
  name                = var.service_name
  location            = var.region
  ingress             = var.ingress
  deletion_protection = var.deletion_protection
  labels              = local.common_labels

  template {
    service_account                  = google_service_account.runtime.email
    execution_environment            = var.execution_environment
    max_instance_request_concurrency = var.concurrency
    timeout                          = "${var.request_timeout_seconds}s"
    labels                           = local.common_labels

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    containers {
      image = var.image

      ports {
        name           = "http1"
        container_port = var.container_port
      }

      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }

        # cpu_idle = true  => request-based billing (CPU throttled between
        # requests). This is THE cost decision of the whole migration: idle
        # instance time is free, so an idle day costs ~0. Flipping this to false
        # ("CPU always allocated") silently recreates a ~$100+/mo always-on
        # bill. Background work (outbox drain, NATS consumers, hold expiry)
        # instead gets CPU whenever a request is in flight -- that is what the
        # Cloud Scheduler tick below is for.
        cpu_idle          = true
        startup_cpu_boost = var.startup_cpu_boost
      }

      dynamic "env" {
        for_each = var.env

        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = var.secret_env

        content {
          name = env.key
          value_source {
            secret_key_ref {
              secret  = env.value.secret
              version = env.value.version
            }
          }
        }
      }

      dynamic "startup_probe" {
        for_each = var.enable_startup_probe ? [1] : []

        content {
          # The packed image boots ~20 processes; give it a generous window
          # before Cloud Run gives up, otherwise a slow cold start looks like a
          # crash loop.
          initial_delay_seconds = var.startup_probe_initial_delay_seconds
          period_seconds        = var.startup_probe_period_seconds
          timeout_seconds       = var.startup_probe_timeout_seconds
          failure_threshold     = var.startup_probe_failure_threshold

          http_get {
            path = var.health_check_path
            port = var.container_port
          }
        }
      }

      # Some credentials have to be a FILE, not an env var — notification-service
      # reads the FCM service-account JSON off disk and refuses to start without
      # it. Cloud Run mounts a whole directory, so mount_path is the directory
      # and the secret's `path` is the filename inside it.
      dynamic "volume_mounts" {
        for_each = var.secret_volumes

        content {
          name       = volume_mounts.key
          mount_path = volume_mounts.value.mount_path
        }
      }
    }

    dynamic "volumes" {
      for_each = var.secret_volumes

      content {
        name = volumes.key

        secret {
          secret       = volumes.value.secret
          default_mode = 0444

          items {
            version = volumes.value.version
            path    = volumes.value.file_name
            mode    = 0444
          }
        }
      }
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  lifecycle {
    # CI (GH Actions -> WIF -> `gcloud run deploy`) owns the image tag. Without
    # this, every `terraform plan` would try to roll prod back to whatever tag
    # is pinned in tfvars. Terraform owns the SHAPE of the service; CI owns the
    # contents.
    ignore_changes = [
      template[0].containers[0].image,
      client,
      client_version,
    ]
  }

  depends_on = [
    google_secret_manager_secret_iam_member.runtime_accessor,
  ]
}

# Public ingress: the gateway is the auth boundary (it strips/sets X-User-ID),
# exactly as it was behind the GKE ingress. Cloud Run IAM is NOT the auth layer.
resource "google_cloud_run_v2_service_iam_member" "public_invoker" {
  count = var.allow_unauthenticated ? 1 : 0

  project  = var.project_id
  location = google_cloud_run_v2_service.app.location
  name     = google_cloud_run_v2_service.app.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

########################################
# Cloud Run job: vihi-migrate
########################################

# Same image, MODE=migrate: runs every service's migrations sequentially and
# exits. CI executes this before each `run deploy`.
resource "google_cloud_run_v2_job" "migrate" {
  count = var.enable_migrate_job ? 1 : 0

  project             = var.project_id
  name                = var.migrate_job_name
  location            = var.region
  deletion_protection = false
  labels              = local.common_labels

  template {
    task_count  = 1
    parallelism = 1

    template {
      service_account       = google_service_account.runtime.email
      execution_environment = var.execution_environment
      max_retries           = var.migrate_max_retries
      timeout               = "${var.migrate_timeout_seconds}s"

      containers {
        image = var.image

        resources {
          limits = {
            cpu    = var.migrate_cpu
            memory = var.migrate_memory
          }
        }

        dynamic "env" {
          for_each = local.job_env

          content {
            name  = env.key
            value = env.value
          }
        }

        dynamic "env" {
          for_each = var.secret_env

          content {
            name = env.key
            value_source {
              secret_key_ref {
                secret  = env.value.secret
                version = env.value.version
              }
            }
          }
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].template[0].containers[0].image,
      client,
      client_version,
    ]
  }

  depends_on = [
    google_secret_manager_secret_iam_member.runtime_accessor,
  ]
}

########################################
# Cloud Scheduler tick
########################################

# Wakes the instance every N minutes and holds the request ~20s so throttled
# background work (outbox drain, NATS consumers, booking-hold expiry) gets CPU.
# This is the ENTIRE "background processing while idle" budget: ~$2-4/mo.
#
# TRADEOFF -- no OIDC token is attached. /internal/tick is deliberately a public
# but cheap, side-effect-free endpoint (it only lets already-queued work run),
# and the service must stay `allUsers`-invokable anyway for api.vihi.now, so an
# OIDC token would buy nothing at the Cloud Run IAM layer. If /internal/tick
# ever becomes expensive or side-effecting, set `tick_oidc_service_account_email`
# and gate the route on the token in caddy/gateway instead.
resource "google_cloud_scheduler_job" "tick" {
  count = var.enable_tick_scheduler ? 1 : 0

  project          = var.project_id
  region           = var.region
  name             = var.tick_job_name
  description      = "Periodic wake-up so CPU-throttled background workers drain (see SERVERLESS_MIGRATION_PLAN.md Phase 3.3)."
  schedule         = var.tick_schedule
  time_zone        = var.tick_time_zone
  attempt_deadline = "${var.tick_attempt_deadline_seconds}s"

  retry_config {
    retry_count = var.tick_retry_count
  }

  http_target {
    http_method = "GET"
    uri         = var.tick_url

    dynamic "oidc_token" {
      for_each = length(trimspace(var.tick_oidc_service_account_email)) > 0 ? [1] : []

      content {
        service_account_email = var.tick_oidc_service_account_email
        audience              = var.tick_url
      }
    }
  }
}
