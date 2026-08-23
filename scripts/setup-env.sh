#!/usr/bin/env bash
# Source this file to configure the shell for Floci local AWS emulation.
# Usage: source scripts/setup-env.sh

set -euo pipefail

export AWS_ENDPOINT_URL="${AWS_ENDPOINT_URL:-http://localhost:4566}"
export AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-test}"
export AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-test}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-east-1}"
export AWS_REGION="${AWS_REGION:-$AWS_DEFAULT_REGION}"

# Optional: force Terraform/Terragrunt child processes to inherit emulator settings
export TF_VAR_aws_endpoint="$AWS_ENDPOINT_URL"

echo "Floci emulator environment loaded:"
echo "  AWS_ENDPOINT_URL=$AWS_ENDPOINT_URL"
echo "  AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID"
echo "  AWS_SECRET_ACCESS_KEY=***"
echo "  AWS_DEFAULT_REGION=$AWS_DEFAULT_REGION"
