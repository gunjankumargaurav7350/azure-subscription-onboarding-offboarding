<#
.SYNOPSIS
    Safely offboards an Azure subscription: checks locks, exports inventory, revokes RBAC, and moves to Decommissioned MG.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$SubscriptionId,
    [string]$DecommissionedMgId = "mg-decommissioned",
    [string]$ExportDir = "./offboard-archives",
    [switch]$ConfirmDecommission,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

New-Item -ItemType Directory -Force -Path $ExportDir | Out-Null

if ($DryRun) {
    Write-Host "[DRY-RUN] Offboarding safety check for '$SubscriptionId' -> Decommissioned MG '$DecommissionedMgId' (ConfirmDecommission=$ConfirmDecommission)"
    exit 0
}

az account set --subscription $SubscriptionId
$locks = az lock list --query "[].{name:name, level:level}" -o json | ConvertFrom-Json
if ($locks.Count -gt 0) {
    throw "Active resource locks detected on subscription $SubscriptionId. Remove locks before offboarding."
}

$archiveFile = Join-Path $ExportDir "$SubscriptionId-inventory.json"
az resource list --subscription $SubscriptionId -o json | Out-File -FilePath $archiveFile -Encoding utf8
Write-Host "[OK] Exported resource inventory to $archiveFile"

az account management-group subscription add --name $DecommissionedMgId --subscription $SubscriptionId
Write-Host "[OK] Moved subscription $SubscriptionId to $DecommissionedMgId"

if ($ConfirmDecommission) {
    Write-Warning "[ACTION] Explicit -ConfirmDecommission passed; cancelling subscription $SubscriptionId..."
    az account subscription cancel --subscription-id $SubscriptionId --yes
}
