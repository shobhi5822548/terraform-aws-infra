# Terraform AWS Infrastructure

This project uses reusable Terraform modules to deploy a VPC, security group,
IAM role, and Amazon Linux EC2 instance running a small Flask app.

All four environments are wired to the base VPC, security-group, IAM, and EC2
modules. ALB, RDS, and ElastiCache are optional and disabled by default. This
change has only been validated; no AWS resources have been applied.

## Repository map

```text
.
├── environments/
│   ├── dev/          # Dev Terraform root, variables, outputs, tfvars
│   ├── qa/           # QA configuration and independent state
│   ├── uat/          # UAT configuration and independent state
│   └── prod/         # Production configuration and independent state
├── modules/
│   ├── vpc/          # VPC, two public subnets, two private subnets and routes
│   ├── security-group/ # App port 5000; optional SSH ingress
│   ├── iam/          # EC2 role, SSM policy attachment and profile
│   ├── ec2/          # Amazon Linux instance and userdata.sh
│   ├── alb/          # HTTP ALB, target group, listener and target attachment
│   ├── rds/          # Private PostgreSQL database and managed master secret
│   ├── elasticache/  # Private single-node Redis cache
│   └── ec2-auto-stop/ # EventBridge Scheduler module; not wired into envs
├── provider.tf       # Root AWS provider configuration
├── versions.tf       # Terraform and AWS provider constraints
├── variables.tf      # Root configuration variables
├── locals.tf         # Shared root locals/tags
└── .terraform.lock.hcl # Locked provider versions
```

`main.tf.bak` and `outputs.tf.bak` are archived root configuration files and
are not loaded by Terraform. Run Terraform from an environment directory, not
from the repository root.

## What the Terraform files do

| File | Purpose |
| --- | --- |
| `environments/<name>/main.tf` | Composes modules for one environment. |
| `environments/<name>/variables.tf` | Declares the inputs accepted by that environment. |
| `environments/<name>/terraform.tfvars` | Supplies that environment's values, such as region, CIDRs, and instance type. |
| `environments/<name>/provider.tf` | Configures the AWS provider for that environment. |
| `environments/<name>/versions.tf` | Sets Terraform and provider version requirements. |
| `environments/<name>/outputs.tf` | Prints useful IDs and addresses after deployment. |
| `modules/<module>/main.tf` | Defines the AWS resources for that reusable module. |
| `modules/<module>/variables.tf` | Declares the inputs required by the module. |
| `modules/<module>/outputs.tf` | Exposes values for other modules or Terraform users. |
| `modules/ec2/userdata.sh` | Installs and starts the Flask application on the EC2 instance. |

## What is in the dev environment?

The [dev `main.tf`](environments/dev/main.tf) connects the modules in dependency
order:

1. VPC creates two public subnets for ALB and two isolated private subnets for
   data services.
2. Security group uses the VPC ID and leaves SSH closed by default.
3. IAM creates the EC2 role and instance profile with
   `AmazonSSMManagedInstanceCore`.
4. EC2 receives the subnet ID, security-group ID, and instance-profile name.
5. ALB, RDS, and ElastiCache module calls are controlled by `enable_alb`,
   `enable_rds`, and `enable_elasticache`, all false by default.

The [dev `terraform.tfvars`](environments/dev/terraform.tfvars) supplies the
project name, environment, AWS region, instance type, and network CIDRs. It
currently allows port 5000 from `0.0.0.0/0`; that makes the demo app publicly
reachable. SSH is closed by default. Change the app CIDR to your trusted public
IP with `/32` if you do not want the app open to everyone.

## Step-by-step: deploy dev from PowerShell

Run these commands from the repository root.

### 1. Set up AWS credentials

If you do not already have an AWS CLI profile, configure one locally:

```powershell
aws configure --profile terraform-dev
$env:AWS_PROFILE = "terraform-dev"
aws sts get-caller-identity
```

Enter credentials only in the AWS CLI prompts. Never put access keys in
Terraform files, tfvars, or Git. If your AWS profile is already configured,
select it with `AWS_PROFILE` or continue using your default profile.

### 2. Format, initialize, and validate

```powershell
terraform fmt -recursive
terraform -chdir=environments\dev init
terraform -chdir=environments\dev validate
```

### 3. Review the plan

```powershell
terraform -chdir=environments\dev plan
```

Terraform automatically loads `environments/dev/terraform.tfvars` because the
`-chdir` option selects that folder. With the checked-in dev values, no
Terraform variable input should be required. With optional services disabled,
a fresh plan creates the base network, security group, IAM resources, and EC2.
Enabling ALB, RDS, or ElastiCache adds those resources to the plan.

If Terraform prompts for `var.environment` or another required variable, stop:
check that the command includes `-chdir=environments\dev` and that the
environment's `terraform.tfvars` exists. Do not enter AWS credentials as
Terraform variable values.

### 4. Apply only after reviewing the plan

```powershell
terraform -chdir=environments\dev apply
```

Terraform displays a plan and asks for confirmation. Type `yes` only if the
resources, region, and changes are what you expect. No other value is required
for this environment. Applying creates billable AWS resources.

## Test ALB, RDS, and ElastiCache one at a time

These modules are wired into each environment but remain off by default. To
test one service, edit that environment's `terraform.tfvars` and set only its
flag to `true`, then run `validate` and `plan` before applying:

```hcl
enable_alb         = true
enable_rds         = false
enable_elasticache = false
```

For Redis, set only `enable_elasticache = true`; for PostgreSQL, set only
`enable_rds = true`. After testing, set the flag back to `false` and review the
plan before applying the removal. The ALB serves HTTP on port 80; when enabled,
the EC2 security group accepts port 5000 only from the ALB security group.
RDS and Redis use private subnets and accept traffic only from the EC2 security
group.

The Redis module uses the requested single-node `aws_elasticache_cluster`
resource and does not enable in-transit or at-rest encryption. Keep it as a
private development/test cache; use an encrypted replication group and review
production security requirements before production use.

### 5. Read outputs and verify the app

```powershell
terraform -chdir=environments\dev output
$publicIp = terraform -chdir=environments\dev output -raw public_ip
(Invoke-WebRequest "http://${publicIp}:5000").Content
```

The expected response is `Terraform Modular Project Running`. For terminal and
AWS Console checks, SSM verification, and cleanup, follow the
[dev walkthrough](environments/dev/README.md).

## Other environments

See the [environment deployment guide](environments/README.md) for QA, UAT,
and production values and the deployment order. Configure remote state and
locking before deploying production.
