# Terraform AWS Infrastructure

This project uses reusable Terraform modules to deploy a VPC, security group,
IAM role, and Amazon Linux EC2 instance running a small Flask app.

**Only `dev` is ready to deploy.** QA, UAT, and production currently contain
environment scaffolds, not complete module configurations.

## Repository map

```text
.
├── environments/
│   ├── dev/          # Runnable Terraform root, variables, outputs, tfvars
│   ├── qa/           # Scaffold; not deployable yet
│   ├── uat/          # Scaffold; not deployable yet
│   └── prod/         # Scaffold; not deployable yet
├── modules/
│   ├── vpc/          # VPC, public subnet, internet gateway and route
│   ├── security-group/ # App port 5000; optional SSH ingress
│   ├── iam/          # EC2 role, SSM policy attachment and profile
│   ├── ec2/          # Amazon Linux instance and userdata.sh
│   ├── ec2-auto-stop/ # EventBridge Scheduler module; not wired into dev
│   ├── alb/          # Placeholder
│   └── rds/          # Placeholder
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

1. VPC creates a VPC and public subnet.
2. Security group uses the VPC ID.
3. IAM creates the EC2 role and instance profile with
   `AmazonSSMManagedInstanceCore`.
4. EC2 receives the subnet ID, security-group ID, and instance-profile name.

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
Terraform variable input should be required. On the first deployment, expect
10 resources to be added. If the stack is already deployed and unchanged,
expect **No changes**.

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

See the [environment deployment guide](environments/README.md). Do not run
`plan` or `apply` in QA, UAT, or prod until their module calls, variables,
provider setup, and outputs have been implemented. Configure remote state and
locking before deploying production.
