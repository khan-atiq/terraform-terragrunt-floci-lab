#!/usr/bin/env bash
# Create the S3 bucket and DynamoDB table used by Terragrunt remote state.
# Run once after starting Floci.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=setup-env.sh
source "${SCRIPT_DIR}/setup-env.sh"

STATE_BUCKET="${STATE_BUCKET:-terraform-state-local}"
LOCK_TABLE="${LOCK_TABLE:-terraform-state-lock}"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"

echo "Bootstrapping remote state against ${AWS_ENDPOINT_URL} ..."

if aws s3api head-bucket --bucket "${STATE_BUCKET}" 2>/dev/null; then
  echo "S3 bucket '${STATE_BUCKET}' already exists."
else
  aws s3api create-bucket --bucket "${STATE_BUCKET}" --region "${REGION}"
  echo "Created S3 bucket '${STATE_BUCKET}'."
fi

if aws dynamodb describe-table --table-name "${LOCK_TABLE}" --region "${REGION}" >/dev/null 2>&1; then
  echo "DynamoDB table '${LOCK_TABLE}' already exists."
else
  aws dynamodb create-table \
    --table-name "${LOCK_TABLE}" \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region "${REGION}"
  echo "Created DynamoDB table '${LOCK_TABLE}'."
fi

echo "Bootstrap complete."
