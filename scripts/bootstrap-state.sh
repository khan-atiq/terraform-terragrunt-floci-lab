#!/usr/bin/env bash
# Create the S3 bucket used for Terraform remote state in Floci.
# Run once after: floci start && source scripts/setup-env.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=setup-env.sh
source "${SCRIPT_DIR}/setup-env.sh"

STATE_BUCKET="${STATE_BUCKET:-terraform-statefile-local}"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"

echo "Bootstrapping state bucket against ${AWS_ENDPOINT_URL} ..."

if aws s3api head-bucket --bucket "${STATE_BUCKET}" 2>/dev/null; then
  echo "S3 bucket '${STATE_BUCKET}' already exists."
else
  aws s3api create-bucket --bucket "${STATE_BUCKET}" --region "${REGION}"
  echo "Created S3 bucket '${STATE_BUCKET}'."
fi

echo "Done."
