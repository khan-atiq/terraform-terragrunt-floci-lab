# Local AWS Lab — Floci + Terraform + Terragrunt

Test Terraform modules and Terragrunt hierarchy locally using [Floci](https://floci.io/aws/#quickstart), a fast open-source AWS emulator (LocalStack-compatible on port `4566`).

## Prerequisites

| Tool        | Purpose                          |
|-------------|----------------------------------|
| Docker      | Runs Floci (and EC2 containers)  |
| Floci CLI   | Start/stop emulator              |
| Terraform   | Module execution                 |
| Terragrunt  | DRY config + remote state        |
| AWS CLI v2  | Bootstrap S3/DynamoDB state      |

Install Floci:

```bash
curl -fsSL https://floci.io/install.sh | sh
# or: brew install floci-io/floci/floci
```

## Environment variables for the emulator

Export these before running AWS CLI, Terraform, or Terragrunt against Floci:

```bash
export AWS_ENDPOINT_URL=http://localhost:4566
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
```

Or use the helper script:

```bash
source scripts/setup-env.sh
```

With the Floci CLI you can also run:

```bash
eval "$(floci env)"
```

That exports the same variables (`AWS_ENDPOINT_URL`, credentials, region).

## Quick start

### 1. Start Floci

**Option A — Floci CLI (recommended)**

```bash
floci start
# optional persistence across restarts:
# floci start --persist ./data
```

**Option B — Docker Compose**

```bash
docker compose up -d
```

Verify:

```bash
floci status
# or: curl http://localhost:4566
```

### 2. Load environment variables

```bash
source scripts/setup-env.sh
```

### 3. Bootstrap remote state (S3 + DynamoDB lock)

Terragrunt stores state in Floci S3. Bootstrap once:

```bash
chmod +x scripts/*.sh
./scripts/bootstrap-state.sh
```

This creates:

- S3 bucket: `terraform-state-local`
- DynamoDB table: `terraform-state-lock`

### 4. Plan and apply

Apply stacks in order (VPC → Security Group → EC2):

```bash
./scripts/plan-all.sh
./scripts/apply-all.sh
```

Or run individually:

```bash
cd live/local/us-east-1/vpc
terragrunt plan
terragrunt apply

cd ../security-group
terragrunt plan
terragrunt apply

cd ../ec2
terragrunt plan
terragrunt apply
```

Apply from the repo root with `--terragrunt-working-dir`:

```bash
terragrunt run --all plan --terragrunt-working-dir live/local/us-east-1
terragrunt run --all apply --terragrunt-non-interactive --terragrunt-working-dir live/local/us-east-1
```

## Repository layout

```
.
├── root.hcl                    # Remote state, generated provider, shared inputs
├── _envcommon/                 # DRY Terragrunt configs per module type
│   ├── vpc.hcl
│   ├── security-group.hcl
│   └── ec2.hcl
├── modules/                    # Reusable Terraform modules (environment-agnostic)
│   ├── vpc/
│   ├── security-group/
│   └── ec2/
├── live/
│   ├── local/                  # Floci emulator target
│   │   ├── env.hcl
│   │   └── us-east-1/
│   │       ├── region.hcl
│   │       ├── vpc/
│   │       ├── security-group/
│   │       └── ec2/
│   └── prod/                   # Stub for real AWS (is_local = false)
│       ├── env.hcl
│       └── us-east-1/
│           └── region.hcl
├── scripts/
│   ├── setup-env.sh
│   ├── bootstrap-state.sh
│   ├── plan-all.sh
│   └── apply-all.sh
└── docker-compose.yml
```

## How Terragrunt hierarchy works

1. **`root.hcl`** — Included by every stack via `find_in_parent_folders()`. Generates:
   - `backend.tf` (S3 remote state + DynamoDB locking)
   - `provider.tf` (Floci endpoints when `is_local = true`)
2. **`live/local/env.hcl`** — Environment locals: `is_local`, endpoint URL, state bucket.
3. **`live/local/us-east-1/region.hcl`** — Region locals.
4. **`_envcommon/*.hcl`** — Module source, dependencies, and default inputs.
5. **`live/.../<stack>/terragrunt.hcl`** — Thin wrappers that `include` root + envcommon.

## Migrating to real AWS

Module code under `modules/` does not change. To target real AWS:

1. Copy `live/local/` to `live/prod/` (stub already exists).
2. Edit `live/prod/env.hcl`:
   - Set `is_local = false`
   - Set real `aws_account_id`, `state_bucket`, `state_lock_table`
3. Bootstrap the prod state bucket/table in real AWS (once).
4. Unset emulator variables (or use a separate AWS profile):

   ```bash
   unset AWS_ENDPOINT_URL
   export AWS_PROFILE=your-prod-profile
   ```

5. Run Terragrunt from `live/prod/us-east-1/...`.

When `is_local = false`, `root.hcl` generates a standard AWS provider with `allowed_account_ids` and no custom endpoints.

## Sample resources deployed

| Stack           | Resources                                              |
|-----------------|--------------------------------------------------------|
| VPC             | VPC, public/private subnets, IGW, route tables         |
| Security Group  | SG with SSH/HTTP ingress from VPC CIDR                 |
| EC2             | `t3.micro` instance (`ami-amazonlinux2023`) in public subnet |

## Troubleshooting

- **Floci not reachable** — Run `floci start` or `docker compose up -d`.
- **State bucket missing** — Run `./scripts/bootstrap-state.sh`.
- **EC2 apply errors** — Ensure Docker socket is mounted (`/var/run/docker.sock`); Floci launches real containers for EC2.
- **Provider validation errors** — Confirm `is_local = true` in `live/local/env.hcl` so skip flags and endpoints are generated.

## Stop Floci

```bash
floci stop
# or: docker compose down
```

## References

- [Floci Quick Start](https://floci.io/aws/#quickstart)
- [Terraform AWS custom endpoints](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/guides/custom-service-endpoints)
- [Terragrunt documentation](https://terragrunt.gruntwork.io/docs/)
