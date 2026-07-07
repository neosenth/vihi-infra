locals {
  common_labels = merge(
    {
      env        = lower(var.environment)
      project    = lower(replace(var.project_name, "_", "-"))
      managed_by = "terraform"
      stack      = "localization"
    },
    var.labels,
  )

  enabled_services     = toset(var.enabled_services)
  server_project_roles = toset(var.server_project_roles)
  worker_project_roles = toset(var.worker_project_roles)
}

resource "google_project_service" "enabled" {
  for_each = local.enabled_services

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_service_account" "server" {
  project      = var.project_id
  account_id   = var.server_service_account_id
  display_name = "Localization Server (${var.environment})"
  description  = "Runtime identity for the localization server."
}

resource "google_service_account" "worker" {
  project      = var.project_id
  account_id   = var.worker_service_account_id
  display_name = "Localization Worker (${var.environment})"
  description  = "Runtime identity for the localization worker."
}

resource "google_project_iam_member" "server_project_roles" {
  for_each = local.server_project_roles

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.server.email}"
}

resource "google_project_iam_member" "worker_project_roles" {
  for_each = local.worker_project_roles

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_project_iam_member" "server_secret_accessor" {
  count = var.create_runtime_secret_containers ? 1 : 0

  project = var.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${google_service_account.server.email}"
}

resource "google_project_iam_member" "worker_secret_accessor" {
  count = var.create_runtime_secret_containers ? 1 : 0

  project = var.project_id
  role    = "roles/secretmanager.secretAccessor"
  member  = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_storage_bucket" "speech_staging" {
  name                        = var.speech_staging_bucket_name
  project                     = var.project_id
  location                    = var.gcp_region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
  labels                      = local.common_labels

  lifecycle_rule {
    condition {
      age = var.speech_staging_retention_days
    }
    action {
      type = "Delete"
    }
  }

  depends_on = [google_project_service.enabled]
}

resource "google_storage_bucket" "glossary_assets" {
  name                        = var.glossary_bucket_name
  project                     = var.project_id
  location                    = var.gcp_region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
  labels                      = local.common_labels

  versioning {
    enabled = true
  }

  depends_on = [google_project_service.enabled]
}

resource "google_storage_bucket" "transcript_output" {
  count = var.create_transcript_output_bucket ? 1 : 0

  name                        = var.transcript_output_bucket_name
  project                     = var.project_id
  location                    = var.gcp_region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
  labels                      = local.common_labels

  lifecycle_rule {
    condition {
      age = var.transcript_output_retention_days
    }
    action {
      type = "Delete"
    }
  }

  depends_on = [google_project_service.enabled]
}

resource "google_storage_bucket_iam_member" "worker_speech_staging_object_admin" {
  bucket = google_storage_bucket.speech_staging.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_storage_bucket_iam_member" "worker_glossary_assets_object_viewer" {
  bucket = google_storage_bucket.glossary_assets.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_storage_bucket_iam_member" "worker_transcript_output_object_admin" {
  count = var.create_transcript_output_bucket ? 1 : 0

  bucket = google_storage_bucket.transcript_output[0].name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_secret_manager_secret" "server_runtime_credentials" {
  count = var.create_runtime_secret_containers ? 1 : 0

  project   = var.project_id
  secret_id = var.server_runtime_secret_name
  labels    = local.common_labels

  replication {
    auto {}
  }

  depends_on = [google_project_service.enabled]
}

resource "google_secret_manager_secret" "worker_runtime_credentials" {
  count = var.create_runtime_secret_containers ? 1 : 0

  project   = var.project_id
  secret_id = var.worker_runtime_secret_name
  labels    = local.common_labels

  replication {
    auto {}
  }

  depends_on = [google_project_service.enabled]
}

resource "google_service_account_key" "server" {
  count = var.create_runtime_service_account_keys ? 1 : 0

  service_account_id = google_service_account.server.name
  private_key_type   = var.service_account_key_private_key_type
  public_key_type    = var.service_account_key_public_key_type
}

resource "google_service_account_key" "worker" {
  count = var.create_runtime_service_account_keys ? 1 : 0

  service_account_id = google_service_account.worker.name
  private_key_type   = var.service_account_key_private_key_type
  public_key_type    = var.service_account_key_public_key_type
}

resource "google_secret_manager_secret_version" "server_runtime_credentials" {
  count = var.create_runtime_secret_containers && var.create_runtime_service_account_keys && var.store_service_account_keys_in_runtime_secrets ? 1 : 0

  secret      = google_secret_manager_secret.server_runtime_credentials[0].id
  secret_data = base64decode(google_service_account_key.server[0].private_key)
}

resource "google_secret_manager_secret_version" "worker_runtime_credentials" {
  count = var.create_runtime_secret_containers && var.create_runtime_service_account_keys && var.store_service_account_keys_in_runtime_secrets ? 1 : 0

  secret      = google_secret_manager_secret.worker_runtime_credentials[0].id
  secret_data = base64decode(google_service_account_key.worker[0].private_key)
}
