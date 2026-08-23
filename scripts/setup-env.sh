#!/usr/bin/env bash
# Export env vars so AWS CLI / Terragrunt talk to Floci.
# Usage: source scripts/setup-env.sh

export AWS_ENDPOINT_URL="${AWS_ENDPOINT_URL:-http://localhost:4566}"
export AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-test}"
export AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-test}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-east-1}"
export AWS_REGION="${AWS_REGION:-$AWS_DEFAULT_REGION}"

echo "Floci env loaded:"
echo "  AWS_ENDPOINT_URL=$AWS_ENDPOINT_URL"
echo "  AWS_ACCESS_KEY_ID=$AWS_ACCESS_KEY_ID"
echo "  AWS_DEFAULT_REGION=$AWS_DEFAULT_REGION"
