output "pool_name" {
  description = "Workload identity pool resource name."
  value       = google_iam_workload_identity_pool.github.name
}

output "provider_name" {
  description = "Workload identity provider resource name. This is the `workload_identity_provider` input for google-github-actions/auth."
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "deployer_service_account_email" {
  description = "CI deployer service account email. This is the `service_account` input for google-github-actions/auth."
  value       = google_service_account.deployer.email
}

output "deployer_service_account_member" {
  description = "IAM member string for the CI deployer service account."
  value       = local.deployer_member
}

output "attribute_condition" {
  description = "CEL condition enforced on incoming GitHub OIDC tokens."
  value       = local.attribute_condition
}

output "trusted_principals" {
  description = "principalSet members allowed to impersonate the deployer service account."
  value       = local.workload_identity_members
}

output "github_actions_auth_snippet" {
  description = "Ready-to-paste google-github-actions/auth step configuration."
  value       = <<-EOT
    - uses: google-github-actions/auth@v2
      with:
        workload_identity_provider: ${google_iam_workload_identity_pool_provider.github.name}
        service_account: ${google_service_account.deployer.email}
  EOT
}
