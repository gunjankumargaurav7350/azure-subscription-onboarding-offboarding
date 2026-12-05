locals {
  tags = {
    Environment    = var.environment
    SubscriptionId = var.subscription_id
    ManagedBy      = "SubscriptionVending"
  }
}

resource "azurerm_resource_group" "network" {
  name     = "rg-network-spoke-${var.environment}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-spoke-${var.environment}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = var.spoke_address_space
  tags                = local.tags
}

resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "budget-sub-${var.environment}"
  subscription_id = "/subscriptions/${var.subscription_id}"

  amount     = var.monthly_budget_amount
  time_grain = "Monthly"

  time_period {
    start_date = "2026-01-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 80.0
    operator       = "GreaterThan"
    contact_emails = var.alert_emails
  }

  notification {
    enabled        = true
    threshold      = 100.0
    operator       = "GreaterThan"
    contact_emails = var.alert_emails
  }
}
