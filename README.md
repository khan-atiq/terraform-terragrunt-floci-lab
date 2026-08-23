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
terragrunt run --all plan  --working-dir .
terragrunt run --all apply --working-dir .
```

## Destroy

```bash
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
