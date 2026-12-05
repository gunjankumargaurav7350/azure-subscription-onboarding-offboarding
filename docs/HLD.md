# High-Level Design — Azure Subscription Onboarding & Offboarding

## Lifecycle Goals
1. **Consistent Vending (Day 0):** Every new workload subscription starts inside the right Management Group (inheriting Azure Policies), with least-privilege owner RBAC, an IPAM-allocated spoke VNet, and consumption budget alerts at 80% and 100%.
2. **Reversible Decommissioning (End of Life):** Cancelling an Azure subscription prematurely can destroy audit evidence or break shared dependencies. Offboarding separates **quarantine + archival** from **irreversible billing cancellation**.

## Architecture Diagram
![Architecture & Pipeline Flow](./architecture-pipeline-flow.svg)

## Safety & Governance Controls
- **Pre-Offboard Lock Gate:** `az lock list` halts offboarding immediately if any `CanNotDelete` or `ReadOnly` lock remains on the subscription.
- **Inventory Snapshot:** Full `az resource list` JSON is written to `offboard-archives/<subId>-inventory.json` prior to Management Group move.
- **Explicit Cancellation Flag:** `az account subscription cancel` is unreachable unless `-ConfirmDecommission` is explicitly supplied.
