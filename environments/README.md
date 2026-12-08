# Environment deployment guide

## Readiness and order

Deploy environments independently in this order:

1. **Dev** — ready to use. It composes the VPC, security-group, IAM, and EC2
   modules. Follow [the dev guide](dev/README.md).
2. **QA** — scaffold only; its `main.tf` does not call modules yet.
3. **UAT** — scaffold only; its `main.tf` does not call modules yet.
4. **Prod** — scaffold only; its `main.tf` does not call modules yet. Configure a
   remote backend and state locking before using production.

Do not run `plan` or `apply` in QA, UAT, or production until each environment
has a complete module composition, variable declarations, provider
configuration, and outputs. The existing tfvars files alone do not configure
infrastructure.

## Common terminal workflow

Run commands from the repository root in PowerShell. Use the environment folder
as Terraform's working directory so it loads that environment's
`terraform.tfvars` and keeps its state separate.

For each environment after it is fully configured, replace `dev` in these
commands with `qa`, `uat`, or `prod`:

```powershell
terraform -chdir=environments\dev init
terraform fmt -recursive
terraform -chdir=environments\dev validate
terraform -chdir=environments\dev plan
```

Review the plan carefully. Only apply when the planned changes are expected:

```powershell
terraform -chdir=environments\dev apply
```

Terraform asks for confirmation. Type `yes` only after reviewing the plan.

Check outputs after a successful apply:

```powershell
terraform -chdir=environments\dev output
```

Local Terraform state is separate for each environment folder and is not
committed. For shared or production deployments, configure a secure remote
backend with locking first.

## Common AWS Console checks

1. Sign in to the intended AWS account and select the region configured in that
   environment's `terraform.tfvars`.
2. In **VPC**, check the VPC, subnet, internet gateway, and route table.
3. In **EC2 → Instances**, check the instance state, status checks, subnet,
   public IP, security group, and attached IAM role.
4. In **Systems Manager → Fleet Manager** (or **Managed nodes**), confirm the
   EC2 instance is online before using a Session Manager connection.
5. In **EC2 → Security Groups**, review inbound rules. The dev configuration
   exposes application port 5000 to its configured CIDRs; SSH is closed by
   default.

## Common AWS CLI checks

Confirm the active AWS identity before initializing or planning:

```powershell
aws sts get-caller-identity
```

Use the environment's region in AWS CLI commands. Terraform provider region
configuration does not automatically set the AWS CLI region.
