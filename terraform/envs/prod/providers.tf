terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 4.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.6.0"
    }
    # Community provider sponsored (but explicitly NOT supported) by Neon --
    # there is no first-party neondatabase/neon provider.
    # https://neon.com/docs/reference/terraform
    neon = {
      source  = "kislerdm/neon"
      version = ">= 0.13.0, < 1.0.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

# The Cloud Billing Budgets API refuses user Application Default Credentials
# unless a quota project is attached ("requires a quota project, which is not
# set by default"). `user_project_override` sends the X-Goog-User-Project header
# so the call is billed/quota'd against vihi-prod.
#
# Kept as a separate ALIAS rather than added to the default provider: the live
# Cloudflare/AWS/localization modules have worked for months on the plain
# provider and there is no reason to change how their API calls are attributed.
provider "google" {
  alias   = "billing"
  project = var.gcp_project_id
  region  = var.gcp_region

  user_project_override = true
  billing_project       = var.gcp_project_id
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

# Neon org API key. Lives only in the gitignored terraform.tfvars (or
# NEON_API_KEY in the environment). When it is empty the neon module is switched
# off by count, so `plan`/`validate` still work for the rest of the stack.
provider "neon" {
  api_key = length(trimspace(var.neon_api_key)) > 0 ? var.neon_api_key : null
}
