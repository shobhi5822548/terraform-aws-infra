# Environment deployment guide

## Environment values and order

Each environment is an independent Terraform root with its own `main.tf`,
`variables.tf`, provider settings, outputs, and `terraform.tfvars`.

| Environment | Region | VPC CIDR | EC2 type | Status |
| --- | --- | --- | --- | --- |
| Dev | `ap-south-1` | `10.0.0.0/16` | `t3.micro` | Wired; resources were destroyed for manual retesting |
| QA | `ap-south-1` | `10.1.0.0/16` | `t3.micro` | Wired; not applied |
| UAT | `ap-south-1` | `10.2.0.0/16` | `t3.small` | Wired; not applied |
| Prod | `ap-south-1` | `10.100.0.0/16` | `t3.large` | Wired; not applied |

Test in this order: **dev, QA, UAT, then prod**. Each environment has its own
local Terraform state. Always run commands from the repository root and select
the intended environment with `-chdir`; do not copy state files between
environments.

## Command Prompt guides

- For QA, follow [QA Environment - Command Prompt Test Guide](qa/README.md).
- For UAT, follow [UAT Environment - Command Prompt Test Guide](uat/README.md).

These guides use `cmd.exe` commands such as `terraform -chdir=environments\qa
plan`. They stop before `apply` and explain what the plan would create.

The base VPC, security group, IAM, and EC2 modules are configured in all four
environments. ALB, RDS, and ElastiCache are wired as optional modules and have
`enable_alb`, `enable_rds`, and `enable_elasticache` set to `false` by default.
They will not be included in a plan until you turn on their flag.

## Authenticate to AWS

Configure a local AWS CLI profile if needed:

```powershell
aws configure --profile terraform-dev
$env:AWS_PROFILE = "terraform-dev"
aws sts get-caller-identity
```

Use an AWS identity with permissions for the resources you intend to test.
Enter credentials only in the AWS CLI prompts, never in tfvars or Terraform
source files.

## Plan an environment (no resources are created)

Set `$envName` to `dev`, `qa`, `uat`, or `prod`. Terraform automatically reads
that folder's `terraform.tfvars`.

```powershell
$envName = "qa"
terraform fmt -recursive
terraform -chdir="environments\$envName" init
terraform -chdir="environments\$envName" validate
terraform -chdir="environments\$envName" plan
```

No values should be requested with the checked-in tfvars. If Terraform prompts
for `var.environment`, stop and verify the `-chdir` path and tfvars filename.
Read the plan and make sure it names the intended environment and has no
unexpected destroys. **Plan does not deploy anything.**

When you decide to deploy manually, use:

```powershell
terraform -chdir="environments\$envName" apply
```

Review the plan shown by `apply`; type `yes` only when you want to create those
resources. These environments create billable resources.

## Test optional services one at a time

Edit only the selected environment's `terraform.tfvars` and set one flag to
`true`, leaving the other two `false`. For example, to plan the ALB in QA:

```hcl
enable_alb         = true
enable_rds         = false
enable_elasticache = false
```

Then run `validate` and `plan` for QA again. For the other services, set only
`enable_rds = true` or `enable_elasticache = true`. Keep the flag value in
tfvars while the service exists; changing it back to `false` plans to destroy
that service.

- **ALB:** uses the two public subnets, listens on HTTP port 80, and forwards
  to EC2 port 5000. With ALB enabled, EC2 port 5000 is allowed only from the
  ALB security group.
- **RDS:** PostgreSQL runs in the private subnets and accepts port 5432 only
  from the EC2 security group. RDS manages the master password in Secrets
  Manager.
- **ElastiCache:** one Redis cluster runs in the private subnets and accepts
  port 6379 only from the EC2 security group. The requested single-node
  `aws_elasticache_cluster` resource does not enable encryption; keep this
  configuration for development tests, not production data.

For production, configure remote state and locking, restrict public CIDRs,
review Multi-AZ/deletion-protection settings, use HTTPS on the ALB, and use an
encrypted ElastiCache replication group before applying.

## Verify an applied environment

In the AWS Console, select the region from that environment's tfvars. Check:

1. **VPC:** VPC, two public subnets, two private subnets, internet gateway,
   route tables, and subnet associations.
2. **EC2:** instance state and status checks, subnet, security groups, and
   attached IAM instance profile.
3. **Systems Manager:** the EC2 instance should appear online before using
   Session Manager.
4. **ALB (if enabled):** load balancer state, listener, target group, and
   healthy target.
5. **RDS (if enabled):** database state is `Available`; inspect its endpoint
   and managed secret in RDS/Secrets Manager.
6. **ElastiCache (if enabled):** cache state is `available`; inspect its
   endpoint and security group.

Environment-specific terminal and console checks are in each folder's
`README.md`.
