# Shared Terragrunt config for every stack (vpc, security-group, ec2).
# Points Terraform at the Floci local AWS emulator.

locals {
  aws_region   = "us-east-1"
  aws_endpoint = get_env("AWS_ENDPOINT_URL", "http://localhost:4566")
  state_bucket = "terraform-state-local"
  environment  = "local"

  common_tags = {
    Project     = "floci-terragrunt-lab"
    Environment = local.environment
    ManagedBy   = "terragrunt"
  }
}

# Store Terraform state in Floci S3 (with S3 native locking).
remote_state {
  backend = "s3"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    bucket       = local.state_bucket
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.aws_region
    encrypt      = true
    use_lockfile = true

    endpoints = {
      s3 = local.aws_endpoint
    }

    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    use_path_style              = true
  }
}

# Generate provider.tf so every stack talks to Floci on :4566.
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
  region     = "${local.aws_region}"
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    s3  = "${local.aws_endpoint}"
    ec2 = "${local.aws_endpoint}"
    iam = "${local.aws_endpoint}"
    sts = "${local.aws_endpoint}"
  }

  default_tags {
    tags = ${jsonencode(local.common_tags)}
  }
}
EOF
}

# Inputs shared by all modules.
inputs = {
  environment = local.environment
  aws_region  = local.aws_region
  common_tags = local.common_tags
}
