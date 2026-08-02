variable "billing_account_id" {
  description = "Cloud Billing account ID (for example 01A07F-3F3482-CFC833) that owns the budgets."
  type        = string

  validation {
    condition     = length(trimspace(var.billing_account_id)) > 0
    error_message = "billing_account_id must not be empty."
  }
}

variable "filter_projects" {
  description = "Projects the budgets are scoped to, in `projects/<PROJECT_NUMBER>` form. Budgets require the project NUMBER, not the project ID."
  type        = list(string)

  validation {
    condition     = alltrue([for p in var.filter_projects : startswith(p, "projects/")])
    error_message = "filter_projects entries must look like projects/<PROJECT_NUMBER>."
  }
}

variable "budgets" {
  description = <<-EOT
    Budgets to manage. `units` is a whole-currency string (no decimals) in the
    billing account currency. `key` is the stable Terraform map key -- changing
    it recreates the budget.
  EOT
  type = list(object({
    key                = string
    display_name       = string
    units              = string
    currency_code      = optional(string)
    threshold_percents = optional(list(number))
  }))

  validation {
    condition     = length(distinct([for b in var.budgets : b.key])) == length(var.budgets)
    error_message = "budgets[].key values must be unique."
  }
}

variable "default_currency_code" {
  description = "Currency used when a budget does not specify one. Must match the billing account currency (INR for this account)."
  type        = string
  default     = "INR"
}

variable "default_threshold_percents" {
  description = "Alert thresholds (fractions of the budget) used when a budget does not specify its own."
  type        = list(number)
  default     = [0.5, 0.9, 1.0]
}

variable "calendar_period" {
  description = "Budget reset period."
  type        = string
  default     = "MONTH"
}

variable "credit_types_treatment" {
  description = "How credits are applied to the budget spend."
  type        = string
  default     = "INCLUDE_ALL_CREDITS"
}
