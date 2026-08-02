locals {
  # Trust boundary: only tokens minted by GitHub Actions for repos owned by this
  # org can ever exchange for a Google token. Without the attribute condition,
  # ANY GitHub repo on the internet could assume the deployer SA.
  attribute_condition = coalesce(
    var.attribute_condition_override,
    "assertion.repository_owner == '${var.github_org}'",
  )

  # Which workflows may impersonate the deployer SA. Default: the whole org.
  # Narrow to specific repos by setting `allowed_repositories`.
  #
  # Keyed by a STATIC map: the principalSet strings embed the pool's resource
  # name, which is unknown until apply, so they can only be values -- never
  # for_each keys.
  workload_identity_selectors = length(var.allowed_repositories) > 0 ? {
    for repo in var.allowed_repositories : repo => "attribute.repository/${repo}"
    } : {
    (var.github_org) = "attribute.repository_owner/${var.github_org}"
  }

  workload_identity_members = [
    for selector in values(local.workload_identity_selectors) :
    "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/${selector}"
  ]

  deployer_member = "serviceAccount:${google_service_account.deployer.email}"

  project_roles = toset(var.deployer_project_roles)
}

resource "google_iam_workload_identity_pool" "github" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  display_name              = var.pool_display_name
  description               = "GitHub Actions OIDC federation (keyless CI deploys -- no service account JSON keys anywhere)."
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = var.provider_id
  display_name                       = var.provider_display_name
  description                        = "GitHub Actions OIDC provider restricted to the ${var.github_org} org."

  attribute_condition = local.attribute_condition

  attribute_mapping = merge(
    {
      "google.subject"             = "assertion.sub"
      "attribute.actor"            = "assertion.actor"
      "attribute.aud"              = "assertion.aud"
      "attribute.repository"       = "assertion.repository"
      "attribute.repository_owner" = "assertion.repository_owner"
      "attribute.ref"              = "assertion.ref"
    },
    var.extra_attribute_mapping,
  )

  oidc {
    issuer_uri        = var.oidc_issuer_uri
    allowed_audiences = var.oidc_allowed_audiences
  }
}

########################################
# Deployer service account
########################################

resource "google_service_account" "deployer" {
  project      = var.project_id
  account_id   = var.deployer_service_account_id
  display_name = "GitHub Actions deployer (${var.environment})"
  description  = "Pushes images to Artifact Registry, runs the migrate job and deploys the Cloud Run service."
}

resource "google_service_account_iam_member" "workload_identity_user" {
  for_each = local.workload_identity_selectors

  service_account_id = google_service_account.deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/${each.value}"
}

resource "google_project_iam_member" "deployer_project_roles" {
  for_each = local.project_roles

  project = var.project_id
  role    = each.value
  member  = local.deployer_member
}

# `gcloud run deploy` sets the service's runtime identity, which requires
# actAs on that SA. Scoped to the single runtime SA rather than granted
# project-wide (project-wide serviceAccountUser is a privilege-escalation path).
resource "google_service_account_iam_member" "deployer_acts_as_runtime" {
  # NOT `count = runtime_service_account_name != ""`: that name comes from the
  # cloud-run-app module and is unknown at plan time, which makes count
  # unresolvable. The toggle has to be a statically known boolean.
  count = var.grant_act_as_runtime_service_account ? 1 : 0

  service_account_id = var.runtime_service_account_name
  role               = "roles/iam.serviceAccountUser"
  member             = local.deployer_member
}
