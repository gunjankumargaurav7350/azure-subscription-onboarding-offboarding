output "spoke_vnet_id" {
  description = "Resource ID of the onboarded spoke VNet."
  value       = azurerm_virtual_network.spoke.id
}

output "budget_id" {
  description = "Subscription monthly budget ID."
  value       = azurerm_consumption_budget_subscription.monthly.id
}
