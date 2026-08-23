#!/usr/bin/env bash
# Plan all local stacks in dependency order.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIVE_DIR="${ROOT_DIR}/live/local/us-east-1"

# shellcheck source=setup-env.sh
source "${ROOT_DIR}/scripts/setup-env.sh"

STACKS=(vpc security-group ec2)

for stack in "${STACKS[@]}"; do
  echo "========== terragrunt plan: ${stack} =========="
  terragrunt plan --terragrunt-non-interactive \
    --terragrunt-working-dir "${LIVE_DIR}/${stack}"
done

echo "All plans finished."
