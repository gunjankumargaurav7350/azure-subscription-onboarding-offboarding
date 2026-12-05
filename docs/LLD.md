# Low-Level Design — Azure Subscription Onboarding & Offboarding

## Config & Terraform Baseline
- **`config/subscriptions.example.json`**: Defines `subscriptionId`, `subscriptionName`, `managementGroupId`, `ownerPrincipalId`, `monthlyBudgetUsd`, `environment`, and `costCenter`.
- **`terraform/onboarding/main.tf`**: Deploys `azurerm_resource_group.network`, `azurerm_virtual_network.spoke`, and `azurerm_consumption_budget_subscription.monthly` (80% & 100% email thresholds).

## Script Parameters
| Script | Key Parameters | Behavior |
| :--- | :--- | :--- |
| `Onboard-AzureSubscription.ps1` | `-ConfigPath`, `-DryRun` | Assigns MG, creates `Contributor` RBAC, runs Terraform onboarding stack |
| `Offboard-AzureSubscription.ps1` | `-SubscriptionId`, `-DecommissionedMgId`, `-ExportDir`, `-ConfirmDecommission`, `-DryRun` | Checks locks, exports resource JSON, moves to `mg-decommissioned`, optionally cancels |

```mermaid
sequenceDiagram
    autonumber
    participant OP as Platform Admin
    participant ON as Onboard-AzureSubscription.ps1
    participant OFF as Offboard-AzureSubscription.ps1
    participant AZ as Azure ARM / MG
    OP->>ON: -ConfigPath subscriptions.example.json
    ON->>AZ: az account management-group subscription add + role assignment
    ON->>AZ: terraform apply (Spoke VNet + Budget)
    Note over OP,AZ: Subscription Offboarding
    OP->>OFF: -SubscriptionId <GUID>
    OFF->>AZ: az lock list (must be empty)
    OFF->>AZ: az resource list > inventory.json
    OFF->>AZ: Move to mg-decommissioned
```
