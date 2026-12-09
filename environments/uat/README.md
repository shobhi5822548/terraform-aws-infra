# UAT Environment - Command Prompt Test Guide

Use this guide in Windows Command Prompt (`cmd.exe`). It validates Terraform
configuration and creates a plan only. It does not run `terraform apply` and
does not create AWS resources.

Test UAT only after you have finished QA and are comfortable reviewing plans.

## Step 1: Open Command Prompt

Open Command Prompt and move to the repository:

```cmd
cd /d "C:\Users\sshobanb\OneDrive - Capgemini\Desktop\terraform-aws-infra"
```

Confirm the active folder:

```cmd
cd
dir
```

You should see `environments`, `modules`, `README.md`, and the Terraform
configuration files.

## Step 2: Check AWS CLI and Terraform

```cmd
aws --version
terraform version
```

Both commands must show a version. If either command is not recognized, stop
and install that tool before continuing.

## Step 3: Configure and verify AWS credentials

Use the same AWS profile as QA, or configure a separate UAT profile:

```cmd
aws configure --profile terraform-uat
set AWS_PROFILE=terraform-uat
aws sts get-caller-identity
```

Enter AWS credentials only in the `aws configure` prompts. Do not place AWS
access keys in Terraform or tfvars files.

The `get-caller-identity` command should return the UAT account/role identity.
If it fails, rerun `aws configure --profile terraform-uat`.

## Step 4: Review UAT values

Open the UAT tfvars file:

```cmd
notepad environments\uat\terraform.tfvars
```

The file should contain:

```hcl
project_name = "terraform-aws-infra"
environment  = "uat"
aws_region   = "ap-south-1"

instance_type        = "t3.small"
vpc_cidr             = "10.2.0.0/16"
public_subnet_cidr   = "10.2.1.0/24"
public_subnet_cidr_2 = "10.2.2.0/24"
private_subnet_cidrs = ["10.2.101.0/24", "10.2.102.0/24"]
allowed_cidr_blocks  = ["0.0.0.0/0"]

enable_alb         = true
enable_rds         = true
enable_elasticache = true
```

UAT uses a separate `10.2.0.0/16` network and a larger `t3.small` EC2 instance.
ALB, RDS, and Redis are enabled for the complete-stack test.

## Step 5: Format Terraform files

```cmd
terraform fmt -recursive
```

Formatting changes files with non-standard spacing but does not create AWS
resources.

## Step 6: Initialize UAT

```cmd
terraform -chdir=environments\uat init
```

What this does:

- Downloads or reuses the AWS provider.
- Loads UAT modules.
- Prepares UAT's local working state and cache.

Continue only after you see:

```text
Terraform has been successfully initialized!
```

## Step 7: Validate UAT

```cmd
terraform -chdir=environments\uat validate
```

Expected result:

```text
Success! The configuration is valid.
```

Validation means Terraform accepts the configuration. It does not prove that
AWS permissions are sufficient or that resources were created.

## Step 8: Create the UAT plan

```cmd
terraform -chdir=environments\uat plan
```

This command:

- Loads UAT tfvars.
- Checks the UAT working state.
- Refreshes known remote resources.
- Shows what would be created, changed, or destroyed.
- Makes no changes to AWS.

Look for UAT names and tags such as:

- `terraform-aws-infra-uat-vpc`
- `terraform-aws-infra-uat-subnet`
- `terraform-aws-infra-uat-sg`
- `terraform-aws-infra-uat-instance`

Review these items:

```text
environment = "uat"
vpc_cidr = "10.2.0.0/16"
instance_type = "t3.small"
Plan: ... to add
0 to change
0 to destroy
```

Stop if the plan proposes unexpected changes or destroys. Do not enter AWS
credentials at a Terraform prompt.

## Test UAT optional ALB

Open UAT tfvars:

```cmd
notepad environments\uat\terraform.tfvars
```

Set only ALB enabled:

```hcl
enable_alb         = true
enable_rds         = false
enable_elasticache = false
```

Run:

```cmd
terraform -chdir=environments\uat validate
terraform -chdir=environments\uat plan
```

Review the plan for HTTP listener port 80, the target group, target instance,
ALB security group, and registration of EC2 port 5000.

Set all three flags back to `false` after the review.

## Test UAT optional RDS

Set only RDS enabled:

```hcl
enable_alb         = false
enable_rds         = true
enable_elasticache = false
```

Run:

```cmd
terraform -chdir=environments\uat validate
terraform -chdir=environments\uat plan
```

Review the plan for private PostgreSQL subnets, RDS subnet group, RDS security
group, and database instance. RDS uses managed master-user credentials rather
than a password stored in Terraform.

Set all three flags back to `false` after the review.

## Test UAT optional Redis

Set only Redis enabled:

```hcl
enable_alb         = false
enable_rds         = false
enable_elasticache = true
```

Run:

```cmd
terraform -chdir=environments\uat validate
terraform -chdir=environments\uat plan
```

Review the plan for Redis private subnets, ElastiCache subnet group, Redis
security group, and one `cache.t3.micro` node.

Set all three flags back to `false` after the review.

## UAT AWS Console view after an apply

Do not expect these resources to exist now; this section is only for later
manual deployment.

In the AWS Console:

1. Select `ap-south-1`.
2. Open `VPC`, and search for the UAT VPC name.
3. Open `VPC -> Subnets`, and confirm public and private UAT subnets.
4. Open `EC2 -> Instances`, and find `terraform-aws-infra-uat-instance`.
5. Confirm the instance state and status checks.
6. Open `Systems Manager -> Managed nodes`, and confirm UAT is online before
   starting a session.

For optional services:

- ALB: check `EC2 -> Load Balancers`, listener, target group, and target health.
- RDS: check `RDS -> Databases`, endpoint, availability, and private subnets.
- Redis: check `ElastiCache -> Redis`, status, endpoint, and security group.

## Apply or cleanup later

To create UAT resources manually:

```cmd
terraform -chdir=environments\uat apply
```

Review the plan and type `yes` only after confirming UAT is the intended
environment.

To remove manually applied UAT resources:

```cmd
terraform -chdir=environments\uat destroy
```

Review the destroy plan and type `yes` only if you intentionally want to remove
UAT.
