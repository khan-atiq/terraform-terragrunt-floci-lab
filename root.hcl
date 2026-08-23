# Root Terragrunt configuration — included by every live stack.
# Switch environments by changing the live/<env>/ path; module code stays the same.

locals {
  env_vars    = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  environment      = local.env_vars.locals.environment
  is_local         = local.env_vars.locals.is_local
  aws_region       = local.region_vars.locals.aws_region
  aws_account_id   = local.env_vars.locals.aws_account_id
  aws_endpoint     = local.env_vars.locals.aws_endpoint
  state_bucket     = local.env_vars.locals.state_bucket
  state_lock_table = local.env_vars.locals.state_lock_table

  common_tags = merge(
    local.env_vars.locals.common_tags,
    {
      ManagedBy   = "terragrunt"
      Environment = local.environment
      Region      = local.aws_region
    }
  )
}

# ---------------------------------------------------------------------------
# Remote state — S3 + DynamoDB locking (works against Floci and real AWS)
# ---------------------------------------------------------------------------
remote_state {
  backend = "s3"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = merge(
    {
      bucket         = local.state_bucket
      key            = "${path_relative_to_include()}/terraform.tfstate"
      region         = local.aws_region
      encrypt        = true
      dynamodb_table = local.state_lock_table
    },
    local.is_local ? {
      endpoint                    = local.aws_endpoint
      dynamodb_endpoint           = local.aws_endpoint
      skip_credentials_validation = true
      skip_metadata_api_check     = true
      skip_region_validation      = true
      skip_requesting_account_id  = true
      use_path_style              = true
      force_path_style            = true
    } : {}
  )
}

# ---------------------------------------------------------------------------
# Generated provider — endpoint overrides only when is_local = true
# ---------------------------------------------------------------------------
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "${local.aws_region}"

%{ if local.is_local ~}
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    s3             = "${local.aws_endpoint}"
    dynamodb       = "${local.aws_endpoint}"
    ec2            = "${local.aws_endpoint}"
    iam            = "${local.aws_endpoint}"
    sts            = "${local.aws_endpoint}"
    sqs            = "${local.aws_endpoint}"
    sns            = "${local.aws_endpoint}"
    lambda         = "${local.aws_endpoint}"
    ssm            = "${local.aws_endpoint}"
    secretsmanager = "${local.aws_endpoint}"
    route53        = "${local.aws_endpoint}"
  }

  default_tags {
    tags = ${jsonencode(local.common_tags)}
  }
%{ else ~}
  allowed_account_ids = ["${local.aws_account_id}"]

  default_tags {
    tags = ${jsonencode(local.common_tags)}
  }
%{ endif ~}
}
EOF
}

# ---------------------------------------------------------------------------
# Shared inputs passed to every module (override per-stack as needed)
# ---------------------------------------------------------------------------
inputs = {
  environment    = local.environment
  aws_region     = local.aws_region
  aws_account_id = local.aws_account_id
  common_tags    = local.common_tags
}
