# Production environment stub — same module tree, no emulator endpoints.
# Fill in your real account ID and state bucket before use.

locals {
  environment      = "prod"
  is_local         = false
  aws_account_id   = "123456789012" # TODO: replace with your AWS account ID
  aws_endpoint     = ""
  state_bucket     = "my-company-terraform-state" # TODO: replace
  state_lock_table = "terraform-state-lock"

  common_tags = {
    Project = "terragrunt-floci-lab"
    Owner   = "platform-team"
  }
}
