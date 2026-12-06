locals {
  tags = {
    Environment    = var.environment
    SubscriptionId = var.subscription_id
    ManagedBy      = "SubscriptionVending"
  }
}

module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.subscriptions

  name     = "rg-network-spoke-${each.key}-${var.environment}"
  location = var.location
  tags     = local.tags
}

module "spoke_networks" {
  source   = "./modules/network"
  for_each = var.subscriptions

  vnet_name           = "vnet-spoke-${each.key}-${var.environment}"
  location            = module.resource_groups[each.key].location
  resource_group_name = module.resource_groups[each.key].name
  address_space       = each.value.spoke_address_space
  subnets = {
    "snet-workload" = { address_prefixes = each.value.subnet_prefixes }
  }
  tags = local.tags
}

module "budgets" {
  source   = "./modules/subscription_budget"
  for_each = var.subscriptions

  budget_name     = "budget-sub-${each.key}-${var.environment}"
  subscription_id = var.subscription_id
  amount          = var.monthly_budget_amount
  alert_emails    = each.value.alert_emails
}
