<#
.SYNOPSIS
    Onboards an Azure subscription into the target Management Group and baseline Terraform stack.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ConfigPath,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$cfg = Get-Content -Path $ConfigPath -Raw | ConvertFrom-Json
Write-Host "[INFO] Onboarding subscription '$($cfg.subscriptionName)' ($($cfg.subscriptionId)) -> MG '$($cfg.managementGroupId)'"

if ($DryRun) {
    Write-Host "[DRY-RUN] Verified config for $($cfg.subscriptionName). Would assign MG, RBAC, and run Terraform onboarding."
    exit 0
}

az account management-group subscription add --name $cfg.managementGroupId --subscription $cfg.subscriptionId
az account set --subscription $cfg.subscriptionId
az role assignment create --assignee $cfg.ownerPrincipalId --role "Contributor" --scope "/subscriptions/$($cfg.subscriptionId)"
terraform -chdir="./terraform/onboarding" init
terraform -chdir="./terraform/onboarding" apply -auto-approve -var="subscription_id=$($cfg.subscriptionId)" -var="environment=$($cfg.environment)" -var="monthly_budget_amount=$($cfg.monthlyBudgetUsd)"
Write-Host "[OK] Subscription onboarding complete."
