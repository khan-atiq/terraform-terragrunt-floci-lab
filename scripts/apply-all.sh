#!/usr/bin/env bash
# Apply all local stacks in dependency order.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIVE_DIR="${ROOT_DIR}/live/local/us-east-1"

# shellcheck source=setup-env.sh
source "${ROOT_DIR}/scripts/setup-env.sh"

STACKS=(vpc security-group ec2)

for stack in "${STACKS[@]}"; do
  echo "========== terragrunt apply: ${stack} =========="
  terragrunt apply -auto-approve --terragrunt-non-interactive \
    --terragrunt-working-dir "${LIVE_DIR}/${stack}"
done

echo "All stacks applied."
