# High-Level Design (HLD) — Azure Subscription Onboarding & Offboarding Automation

## 1. Objective & Scope
Standardize end-to-end Azure subscription vending (Management Group placement, RBAC, spoke VNet, monthly FinOps budget) and safe decommissioning (lock check, inventory backup, RBAC cleanup, MG quarantine).

## 2. Architecture & Flow Diagram
<p align="center">
  <img src="./architecture-pipeline-flow.svg" alt="Azure Subscription Onboarding & Offboarding Automation HLD &amp; Pipeline Flow" width="100%" />
</p>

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

## 3. Actors & System Components
- **Cloud Platform Admin**
- **Microsoft Entra ID / Management Groups**
- **Terraform Onboarding Stack**
- **PowerShell Lifecycle Orchestrators**

## 4. Security, Identity & Trust Boundaries
- Onboarding places subscriptions strictly under governed Management Groups (`LandingZones-Corp`) with non-overlapping IPAM CIDRs and 80%/100% budget alerts.
- Offboarding enforces a hard pre-flight lock check (`az lock list`), exports a JSON resource inventory snapshot before moving to `mg-decommissioned`, and blocks `az account subscription cancel` unless `-ConfirmDecommission` is explicitly supplied.

## 5. CI/CD Pipeline Design
```mermaid
flowchart LR
    T["Trigger: Push / PR / Dispatch"] --> S1["bash -n + terraform fmt & validate"]
    S1 --> S2["Onboard-AzureSubscription.ps1 -DryRun"]
    S2 --> S3["Offboard-AzureSubscription.ps1 -DryRun"]
```

## 6. Non-Functional Requirements & Reliability
- **Idempotency:** All Terraform modules and dry-run/validation scripts can be re-executed safely without side effects.
- **Auditability:** Every CI/CD execution logs exit codes, diff summaries, and policy checks in GitHub Actions (`.github/workflows/subscription-lifecycle.yml`) and Azure DevOps (`azure-pipelines.yml`).
- **Portability:** Validated across Linux CI runners (`ubuntu-latest`) and Windows workstations (`PowerShell` + `Git Bash`).
