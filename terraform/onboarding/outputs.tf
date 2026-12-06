output "spoke_vnet_ids" {
  description = "Map of onboarded Spoke VNet IDs."
  value       = { for k, m in module.spoke_networks : k => m.vnet_id }
}

output "budget_ids" {
  description = "Map of Consumption Budget IDs."
  value       = { for k, m in module.budgets : k => m.id }
}
