# Low-Level Design — Azure Subscription Onboarding & Offboarding

## Parent Input Maps (`terraform/onboarding/variables.tf`)
- `var.subscriptions`: `map(object({ spoke_address_space, subnet_prefixes, alert_emails }))`

## Child Module Inventory (`terraform/onboarding/modules/`)
| Child Module | Resources Provisioned | Key Outputs |
| :--- | :--- | :--- |
| `modules/resource_group` | `azurerm_resource_group` | `id`, `name`, `location` |
| `modules/network` | `azurerm_virtual_network`, `azurerm_subnet` | `vnet_id`, `subnet_ids` |
| `modules/subscription_budget` | `azurerm_consumption_budget_subscription` (80% & 100%) | `id` |

## Execution & Provisioning Sequence
```mermaid
sequenceDiagram
    autonumber
    participant ON as Onboard-AzureSubscription.ps1
    participant P as Parent (terraform/onboarding/)
    participant OFF as Offboard-AzureSubscription.ps1
    ON->>P: terraform apply via for_each var.subscriptions
    OFF->>OFF: Check locks -> Export inventory -> Move to mg-decommissioned
```
