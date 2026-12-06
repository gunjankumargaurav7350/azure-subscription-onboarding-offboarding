variable "location" {
  type        = string
  description = "Primary Azure region."
  default     = "centralindia"
}

variable "environment" {
  type        = string
  description = "Environment tier."
  default     = "prod"
}

variable "subscription_id" {
  type        = string
  description = "Azure Subscription GUID being onboarded."
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "monthly_budget_amount" {
  type        = number
  description = "Default monthly budget cap in USD."
  default     = 1000
}

variable "subscriptions" {
  type = map(object({
    spoke_address_space = list(string)
    subnet_prefixes     = list(string)
    alert_emails        = list(string)
  }))
  description = "Map of subscription onboarding baselines keyed by workload key."
  default = {
    "core" = {
      spoke_address_space = ["10.50.0.0/16"]
      subnet_prefixes     = ["10.50.1.0/24"]
      alert_emails        = ["cloud-ops@example.com"]
    }
  }
}
