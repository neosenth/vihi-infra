locals {
  budgets = { for b in var.budgets : b.key => b }
}

# Cost guardrails for the serverless platform.
#
# The billing account is INR-denominated (01A07F-3F3482-CFC833), so budget
# amounts are rupees, not dollars. Both prod budgets already exist (created by
# hand on 2026-08-02) and are IMPORTED -- see envs/prod/README-IMPORTS.md.
#
# No `all_updates_rule` block is set on purpose: the default notification
# behaviour (email every Billing Account Administrator / Billing Account User)
# is what the hand-made budgets do, and it needs no Pub/Sub topic to exist.
resource "google_billing_budget" "this" {
  for_each = local.budgets

  billing_account = var.billing_account_id
  display_name    = each.value.display_name

  budget_filter {
    projects               = var.filter_projects
    calendar_period        = var.calendar_period
    credit_types_treatment = var.credit_types_treatment
  }

  amount {
    specified_amount {
      currency_code = coalesce(each.value.currency_code, var.default_currency_code)
      units         = each.value.units
    }
  }

  dynamic "threshold_rules" {
    for_each = coalesce(each.value.threshold_percents, var.default_threshold_percents)

    content {
      threshold_percent = threshold_rules.value
      spend_basis       = "CURRENT_SPEND"
    }
  }
}
