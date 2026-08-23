# Simple Floci + Terragrunt lab

Learn Terragrunt by deploying **VPC → Security Group → EC2** into a local AWS emulator ([Floci](https://floci.io/aws/#quickstart)). No real AWS account needed.

## Layout

```
.
├── root.hcl                 # Shared: Floci provider + S3 state backend
├── vpc/terragrunt.hcl       # Creates VPC + subnets
├── security-group/terragrunt.hcl
├── ec2/terragrunt.hcl
├── modules/                 # Terraform module code
│   ├── vpc/
│   ├── security-group/
│   └── ec2/
└── scripts/
    ├── setup-env.sh         # Export Floci env vars
    └── bootstrap-state.sh   # Create S3 bucket for state
```

How it fits together:

1. Each stack folder has a `terragrunt.hcl`.
2. That file `include`s `root.hcl` (shared settings).
3. It points `terraform.source` at a module under `modules/`.
4. `security-group` and `ec2` use `dependency` to read outputs from `vpc`.

## Prerequisites

- Docker
- [Floci](https://floci.io/aws/#quickstart) CLI
- Terraform
- Terragrunt
- AWS CLI

```bash
curl -fsSL https://floci.io/install.sh | sh
```

## Environment variables (Floci)

```bash
export AWS_ENDPOINT_URL=http://localhost:4566
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
```

Or:

```bash
source scripts/setup-env.sh
# or: eval "$(floci env)"
```

## Run

```bash
# 1. Start emulator
floci start

# 2. Env vars
source scripts/setup-env.sh

# 3. Create state bucket (once)
./scripts/bootstrap-state.sh

# 4. Apply in order
cd vpc && terragrunt init && terragrunt apply
cd ../security-group && terragrunt init && terragrunt apply
cd ../ec2 && terragrunt init && terragrunt apply
```

Or from the repo root:

```bash
terragrunt plan --all
terragrunt apply --all
```

## Verify state

Use Terragrunt (not plain `terraform`) — providers and remote state live in the Terragrunt cache / Floci S3.

```bash
# List resources in each stack
cd vpc && terragrunt state list
cd ../security-group && terragrunt state list
cd ../ec2 && terragrunt state list

# Count resources per stack
cd ../vpc && terragrunt state list | wc -l
cd ../security-group && terragrunt state list | wc -l
cd ../ec2 && terragrunt state list | wc -l

# Show one resource
cd ../ec2 && terragrunt state show aws_instance.this

# List state objects in Floci S3
aws s3 ls s3://terraform-state-local/ --recursive
```

From the repo root:

```bash
terragrunt state list --working-dir vpc
terragrunt state list --working-dir security-group
terragrunt state list --working-dir ec2

terragrunt state list --working-dir vpc | wc -l
terragrunt state list --working-dir security-group | wc -l
terragrunt state list --working-dir ec2 | wc -l
```

## Destroy

```bash
terragrunt destroy --all # all at once
or
cd ec2 && terragrunt destroy
cd ../security-group && terragrunt destroy
cd ../vpc && terragrunt destroy

floci stop
```

## What gets created

| Stack           | Resources                          |
|-----------------|------------------------------------|
| vpc             | VPC, public/private subnets, IGW   |
| security-group  | SG with SSH (22) + HTTP (80)       |
| ec2             | t3.micro (`ami-amazonlinux2023`)   |

State is stored in Floci S3 bucket `terraform-state-local`.

## SSH into EC2 (Floci)

Floci runs EC2 as a real Docker container. SSH needs a key imported into Floci first.

```bash
# 1. Create a key (once)
ssh-keygen -t ed25519 -f ~/.ssh/id_test -N ""

# 2. Import into Floci
source scripts/setup-env.sh
aws ec2 import-key-pair \
  --key-name id_test \
  --public-key-material fileb://~/.ssh/id_test.pub

# 3. Re-apply EC2 so the instance gets the key (ec2/terragrunt.hcl uses key_name = "id_test")
cd ec2 && terragrunt apply

# 4. Find SSH port (usually 2200)
docker ps | grep floci-ec2

# 5. Connect as root
chmod 600 ~/.ssh/id_test
ssh -i ~/.ssh/id_test -p 2200 root@localhost
```
