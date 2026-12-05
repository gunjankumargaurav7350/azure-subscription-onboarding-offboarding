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
