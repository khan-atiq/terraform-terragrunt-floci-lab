# Local environment — targets the Floci AWS emulator on localhost:4566.
# To migrate to real AWS, copy this layout under live/prod/ and set is_local = false.

locals {
  environment      = "local"
  is_local         = true
  aws_account_id   = "000000000000"
  aws_endpoint     = get_env("AWS_ENDPOINT_URL", "http://localhost:4566")
  state_bucket     = "terraform-state-local"
  state_lock_table = "terraform-state-lock"

  common_tags = {
    Project = "terragrunt-floci-lab"
    Owner   = "platform-team"
  }
}
