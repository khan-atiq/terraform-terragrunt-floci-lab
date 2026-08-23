#!/usr/bin/env bash
# Create the S3 bucket used by Terragrunt remote state (S3 native lockfile).
# Run once after starting Floci.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=setup-env.sh
source "${SCRIPT_DIR}/setup-env.sh"

STATE_BUCKET="${STATE_BUCKET:-terraform-state-local}"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"

echo "Bootstrapping remote state against ${AWS_ENDPOINT_URL} ..."

if aws s3api head-bucket --bucket "${STATE_BUCKET}" 2>/dev/null; then
  echo "S3 bucket '${STATE_BUCKET}' already exists."
else
  aws s3api create-bucket --bucket "${STATE_BUCKET}" --region "${REGION}"
  echo "Created S3 bucket '${STATE_BUCKET}'."
fi

echo "Bootstrap complete."
