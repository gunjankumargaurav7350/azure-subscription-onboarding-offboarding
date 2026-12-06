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

## Step-by-Step Execution Guide

### Prerequisites
- **Terraform** `>= 1.6.0`
- **Azure CLI** (`az`) with Management Group & Subscription Owner permissions
- **PowerShell** `7+` / `5.1` (or **Bash** `4+`)

### Execution Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/gunjankumargaurav7350/azure-subscription-onboarding-offboarding.git
   cd azure-subscription-onboarding-offboarding
   ```

2. **Validate the subscription vending JSON config**
   Review [config/subscriptions.example.json](./config/subscriptions.example.json), then parse-check it:
   ```powershell
   Get-Content ./config/subscriptions.example.json -Raw | ConvertFrom-Json | Out-Null
   ```

3. **Format, initialize, and validate Parent + Child modules under `terraform/onboarding/`**
   ```bash
   terraform -chdir=terraform/onboarding fmt -check -recursive
   terraform -chdir=terraform/onboarding init -backend=false
   terraform -chdir=terraform/onboarding validate
   ```

4. **Test Onboarding and Offboarding scripts in Dry-Run mode**
   ```powershell
   ./scripts/Onboard-AzureSubscription.ps1 -ConfigPath "./config/subscriptions.example.json" -DryRun
   ./scripts/Offboard-AzureSubscription.ps1 -SubscriptionId "00000000-0000-0000-0000-000000000000" -DryRun
   ```
   *(Bash validation: `bash -n scripts/onboarding-offboarding.sh`)*

5. **Onboard a Live Azure Subscription**
   ```powershell
   az login
   ./scripts/Onboard-AzureSubscription.ps1 -ConfigPath "./config/subscriptions.example.json"
   terraform -chdir=terraform/onboarding plan -out=onboard.tfplan
   terraform -chdir=terraform/onboarding apply onboard.tfplan
   ```

6. **Safely Offboard a Decommissioned Subscription**
   Verifies zero `CanNotDelete`/`ReadOnly` locks, exports `az resource list` into `./offboard-archives`, and moves the subscription to `mg-decommissioned`:
   ```powershell
   ./scripts/Offboard-AzureSubscription.ps1 -SubscriptionId "<SUBSCRIPTION_ID>" -ConfirmDecommission
   ```

7. **CI/CD & Teardown**
   - Workflows: [.github/workflows/subscription-lifecycle.yml](./.github/workflows/subscription-lifecycle.yml) and [azure-pipelines.yml](./azure-pipelines.yml).
   - Destroy landing-zone spoke resources if needed: `terraform -chdir=terraform/onboarding destroy`.

### Module Layout

`terraform/onboarding/` acts as the **Parent module**, wiring `map(object(...))` inputs via `for_each` to child modules under `terraform/onboarding/modules/` (`network`, `resource_group`, `subscription_budget`).

## Design Docs
- [High-Level Design (HLD)](./docs/HLD.md)
- [Low-Level Design (LLD)](./docs/LLD.md)
