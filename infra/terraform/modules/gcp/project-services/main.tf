locals {
  services = toset(var.services)
}

# API enables for the serverless (Cloud Run) platform.
#
# NOTE: `modules/gcp/localization-foundation` also manages a few of these
# (secretmanager, iamcredentials, storage, speech, translate). Managing the same
# API from two resources is harmless here because BOTH set
# `disable_on_destroy = false` -- destroying either resource is a no-op against
# the API state, so the APIs never flap.
resource "google_project_service" "this" {
  for_each = local.services

  project = var.project_id
  service = each.value

  # Never turn an API off from Terraform: a stray `destroy`/`taint` would take
  # the whole platform down and API disables cascade to dependent services.
  disable_on_destroy         = false
  disable_dependent_services = false
}
