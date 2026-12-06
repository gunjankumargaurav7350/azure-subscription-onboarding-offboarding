# Azure Subscription Onboarding & Offboarding Automation

End-to-end **Subscription Lifecycle Automation** for Azure Landing Zones — covering automated **vending (onboarding)** into Management Groups with RBAC, budgets, and spoke networking, as well as **safe decommissioning (offboarding)** with lock checks and inventory archival.

## Repository Layout

```text
.
├── .github/workflows/subscription-lifecycle.yml
├── azure-pipelines.yml
├── config/
│   └── subscriptions.example.json
├── docs/
│   ├── HLD.md
│   ├── LLD.md
│   └── architecture-pipeline-flow.svg
├── scripts/
│   ├── Offboard-AzureSubscription.ps1
│   ├── Onboard-AzureSubscription.ps1
│   └── onboarding-offboarding.sh
└── terraform/onboarding/
    ├── modules/              # Child modules (called via for_each + map)
    │   ├── network/
    │   ├── resource_group/
    │   └── subscription_budget/
    ├── main.tf
    ├── outputs.tf
    ├── variables.tf
    └── versions.tf
```

## Architecture & Pipeline Flow

![Architecture & Pipeline Flow](./docs/architecture-pipeline-flow.svg)

```mermaid
flowchart LR
    ON["Onboard-AzureSubscription.ps1"] --> MG["Assign Management Group + Owner RBAC"]
    MG --> TF["Terraform: Spoke VNet + Consumption Budget (80%/100%)"]
    OFF["Offboard-AzureSubscription.ps1"] --> LCK{"Resource Locks Present?"}
    LCK -- "Yes" --> STOP["Abort & Report Locks"]
    LCK -- "No" --> INV["Export Inventory JSON -> Move to mg-decommissioned"]
```

## Running Locally (Dry-Run)

```powershell
./scripts/Onboard-AzureSubscription.ps1 -ConfigPath config/subscriptions.example.json -DryRun
./scripts/Offboard-AzureSubscription.ps1 -SubscriptionId "00000000-0000-0000-0000-000000000000" -DryRun
```

> **Safety Gate:** `Offboard-AzureSubscription.ps1` moves the subscription to `mg-decommissioned` and archives `az resource list` first. It will **not** cancel billing unless `-ConfirmDecommission` is explicitly passed and zero resource locks exist.

### Module Layout

`terraform/onboarding/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/onboarding/modules/` (`network`, `resource_group`, `subscription_budget`).

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
