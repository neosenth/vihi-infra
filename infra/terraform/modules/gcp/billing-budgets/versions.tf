terraform {
  required_providers {
    # Declared explicitly because the root module passes an ALIASED google
    # provider into this module (`providers = { google = google.billing }`) --
    # the one with user_project_override set, which the Cloud Billing Budgets
    # API requires. Without this block Terraform only warns and guesses.
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
  }
}
