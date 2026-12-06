# High-Level Design — Azure Subscription Onboarding & Offboarding

## Overview
Subscription vending using Parent-Child Terraform modules (`for_each = var.subscriptions`) paired with lock-checked offboarding PowerShell automation.

## Parent & Child Module Architecture
The `terraform/onboarding/` root directory acts strictly as the **Parent (Composition) Layer**, iterating over typed `map(object(...))` input variables using `for_each` to invoke focused **Child Modules** under `terraform/onboarding/modules/`.

```mermaid
flowchart LR
    P["Parent (terraform/onboarding/)"] -->|"for_each = var.subscriptions"| RG["modules/resource_group"]
    P -->|"for_each = var.subscriptions"| VNET["modules/network"]
    P -->|"for_each = var.subscriptions"| BDG["modules/subscription_budget"]
```

## Why Parent/Child Modules with `for_each` + `map`?
1. **No Index-Shift Destruction:** Unlike `count`, removing a middle key from a `map(object(...))` only destroys that specific resource key without cascading replacements across sibling resources.
2. **Clear Ownership Boundaries:** Child modules own single-domain Azure resources and validation constraints, while the Parent layer wires cross-module dependencies (e.g., passing `module.resource_groups[each.value.rg_key].name` or `module.networks[each.value.vnet_key].subnet_ids`).
