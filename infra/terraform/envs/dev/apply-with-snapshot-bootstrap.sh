#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if ! command -v terraform >/dev/null 2>&1; then
  echo "terraform is required."
  exit 1
fi

if ! command -v packer >/dev/null 2>&1; then
  echo "packer is required for MicroOS snapshot bootstrap (brew install packer)."
  exit 1
fi

if ! command -v hcloud >/dev/null 2>&1; then
  echo "hcloud CLI is required for MicroOS snapshot bootstrap (brew install hcloud)."
  exit 1
fi

echo "==> Initializing terraform"
terraform init

echo "==> Phase 1: Ensure MicroOS snapshots exist"
terraform apply \
  -auto-approve \
  -target=terraform_data.kube_hetzner_microos_snapshots \
  -var='hcloud_create_microos_snapshots=true' \
  -var='hcloud_enable_cluster=false'

echo "==> Phase 2: Full apply (cluster + video pipeline)"
terraform apply \
  -auto-approve \
  -var='hcloud_create_microos_snapshots=true' \
  -var='hcloud_enable_cluster=true'

echo "==> Done"
