# Low-Level Design (LLD) — Azure Subscription Onboarding & Offboarding Automation

## 1. Component & File Inventory
| File / Module | Responsibility & Implementation Details |
| :--- | :--- |
| `config/subscriptions.example.json` | Input schema defining `subscriptionId`, `managementGroupId`, `ownerPrincipalId`, `monthlyBudgetUsd`, and `costCenter`. |
| `terraform/onboarding/main.tf` | Provisions spoke `azurerm_resource_group`, `azurerm_virtual_network`, and `azurerm_consumption_budget_subscription` (80% & 100% email thresholds). |
| `scripts/Onboard-AzureSubscription.ps1` | Associates MG, creates owner RBAC assignment, and applies baseline Terraform (with `-DryRun` validation mode). |
| `scripts/Offboard-AzureSubscription.ps1` | Checks resource locks, exports full Azure resource inventory JSON, quarantines to `mg-decommissioned`, and gates cancellation behind `-ConfirmDecommission`. |
| `scripts/onboarding-offboarding.sh` | Bash validation helper for Linux runners. |

## 2. Detailed Execution Sequence (LLD)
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

## 3. Pipeline Stage Specification
| Stage | Tooling / Script | Failure / Gate Behavior |
| :--- | :--- | :--- |
| Stage 1 | Checkout & Setup TF | Fails build immediately on non-zero exit code |
| Stage 2 | bash -n & TF validate | Fails build immediately on non-zero exit code |
| Stage 3 | Onboard Script -DryRun | Fails build immediately on non-zero exit code |
| Stage 4 | Offboard Script -DryRun | Fails build immediately on non-zero exit code |
| Stage 5 | Protected Lifecycle Gate | Fails build immediately on non-zero exit code |

## 4. Error Handling & Exit Codes
- `0` — Validation / policy check / execution succeeded cleanly.
- `1` — Configuration syntax error, missing required inputs, or policy threshold breach.
- `2` — Drift or operational alert condition detected (where applicable, e.g., `terraform plan -detailed-exitcode` or failed job audit).

## 5. Dual CI/CD Implementation Files
- **GitHub Actions:** `.github/workflows/subscription-lifecycle.yml`
- **Azure DevOps Pipelines:** `azure-pipelines.yml`
