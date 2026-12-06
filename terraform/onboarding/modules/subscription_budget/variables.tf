variable "budget_name" {
  type        = string
  description = "Azure Consumption Budget name."
}

variable "subscription_id" {
  type        = string
  description = "Azure Subscription GUID."
}

variable "amount" {
  type        = number
  description = "Monthly budget limit in USD."
}

variable "alert_emails" {
  type        = list(string)
  description = "FinOps alert email recipients."
}
