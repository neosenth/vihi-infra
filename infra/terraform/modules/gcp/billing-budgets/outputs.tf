output "budget_names" {
  description = "Map of budget key => full budget resource name (billingAccounts/<acct>/budgets/<uuid>)."
  value       = { for k, b in google_billing_budget.this : k => b.name }
}

output "budget_display_names" {
  description = "Map of budget key => display name."
  value       = { for k, b in google_billing_budget.this : k => b.display_name }
}
