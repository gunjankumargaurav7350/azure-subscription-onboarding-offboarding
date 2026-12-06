#!/usr/bin/env bash
set -euo pipefail
MODE="${1:-validate}"
if [[ "$MODE" == "validate" ]]; then
  terraform -chdir=./terraform/onboarding fmt -check -recursive
  terraform -chdir=./terraform/onboarding init -backend=false
  terraform -chdir=./terraform/onboarding validate
  echo "[OK] Onboarding Terraform validated."
fi
