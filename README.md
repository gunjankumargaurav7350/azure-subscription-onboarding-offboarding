# Azure Subscription Onboarding & Offboarding Automation

Automated **Enterprise Subscription Vending (Onboarding)** and **Safe Decommissioning (Offboarding)** for Microsoft Azure Landing Zones.

## Lifecycle Workflow
### Onboarding (`Onboard-AzureSubscription.ps1` + Terraform)
1. Associates subscription with target Management Group (`LandingZones/Corp`, `Online`, or `Sandbox`).
2. Assigns least-privilege **Azure RBAC** roles to the workload owner group.
3. Applies mandatory governance tags, **Azure Consumption Budget** alert, **Log Analytics** baseline, and **Spoke VNet**.

### Offboarding (`Offboard-AzureSubscription.ps1`)
1. Pre-flight check for active `CanNotDelete` / `ReadOnly` locks.
2. Exports complete Azure resource inventory snapshot for audit retention.
3. Revokes non-breakglass RBAC role assignments.
4. Moves subscription to the `Decommissioned` Management Group (and cancels only when `-ConfirmDecommission` is explicitly passed).

---

## Architecture Documentation (HLD, LLD & Pipeline Design)

> Full specifications: [**High-Level Design (HLD)**](./docs/HLD.md) · [**Low-Level Design (LLD)**](./docs/LLD.md)

<p align="center">
  <img src="./docs/architecture-pipeline-flow.svg" alt="Azure Subscription Onboarding & Offboarding Automation Architecture &amp; Pipeline Flow" width="100%" />
</p>

### High-Level Design (HLD)
Standardize end-to-end Azure subscription vending (Management Group placement, RBAC, spoke VNet, monthly FinOps budget) and safe decommissioning (lock check, inventory backup, RBAC cleanup, MG quarantine).

```mermaid
flowchart LR
    REQ["Subscription Request"] --> ON["Onboard-AzureSubscription.ps1"]
    ON --> MG1["Attach to LandingZones MG + Assign RBAC"]
    MG1 --> TF["Terraform: Spoke VNet + 80%/100% Consumption Budget"]
    RET["Retire Request"] --> OFF["Offboard-AzureSubscription.ps1"]
    OFF --> LCK{"Active Resource Locks?"}
    LCK -- "Yes" --> ABORT["Abort Safely"]
    LCK -- "No" --> ARC["Export Inventory JSON -> Move to Decommissioned MG"]
```

### CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR / Dispatch"] --> S1["bash -n + terraform fmt & validate"]
    S1 --> S2["Onboard-AzureSubscription.ps1 -DryRun"]
    S2 --> S3["Offboard-AzureSubscription.ps1 -DryRun"]
```

### Low-Level Design (LLD)
| Component / File | Technical Responsibility |
| :--- | :--- |
| `config/subscriptions.example.json` | Input schema defining `subscriptionId`, `managementGroupId`, `ownerPrincipalId`, `monthlyBudgetUsd`, and `costCenter`. |
| `terraform/onboarding/main.tf` | Provisions spoke `azurerm_resource_group`, `azurerm_virtual_network`, and `azurerm_consumption_budget_subscription` (80% & 100% email thresholds). |
| `scripts/Onboard-AzureSubscription.ps1` | Associates MG, creates owner RBAC assignment, and applies baseline Terraform (with `-DryRun` validation mode). |
| `scripts/Offboard-AzureSubscription.ps1` | Checks resource locks, exports full Azure resource inventory JSON, quarantines to `mg-decommissioned`, and gates cancellation behind `-ConfirmDecommission`. |
| `scripts/onboarding-offboarding.sh` | Bash validation helper for Linux runners. |

```mermaid
sequenceDiagram
    autonumber
    participant OP as Platform Operator
    participant ON as Onboard-AzureSubscription.ps1
    participant OFF as Offboard-AzureSubscription.ps1
    participant AZ as Azure Control Plane
    participant TF as Terraform Onboarding
    OP->>ON: ConfigPath (subscriptions.example.json)
    ON->>AZ: az account management-group subscription add + role assignment
    ON->>TF: terraform apply (subscription_id, environment, budget)
    Note over OP,TF: Later during retirement:
    OP->>OFF: SubscriptionId + ExportDir
    OFF->>AZ: az lock list (abort if count > 0)
    OFF->>AZ: az resource list -> save <subId>-inventory.json
    OFF->>AZ: Move subscription to mg-decommissioned
```
