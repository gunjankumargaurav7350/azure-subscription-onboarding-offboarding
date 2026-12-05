variable "subscription_id" {
  type        = string
  description = "Azure Subscription GUID being onboarded."
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "management_group_name" {
  type        = string
  description = "Target Management Group name (e.g. LandingZones-Corp)."
  default     = "LandingZones-Corp"
}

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

variable "spoke_address_space" {
  type        = list(string)
  description = "Non-overlapping CIDR block assigned by IPAM."
  default     = ["10.50.0.0/16"]
}

variable "monthly_budget_amount" {
  type        = number
  description = "Monthly Azure consumption budget threshold in USD."
  default     = 1000
}

variable "alert_emails" {
  type        = list(string)
  description = "FinOps and owner email addresses for budget alerts."
  default     = ["cloud-ops@example.com"]
}
