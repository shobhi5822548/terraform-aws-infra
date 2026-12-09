# QA Environment - Command Prompt Test Guide

Use this guide in Windows Command Prompt (`cmd.exe`). It validates Terraform
configuration and creates a plan only. It does not run `terraform apply` and
does not create AWS resources.

## Step 1: Open Command Prompt

Open Command Prompt and move to the repository:

```cmd
cd /d "C:\Users\sshobanb\OneDrive - Capgemini\Desktop\terraform-aws-infra"
```

Confirm that the folder is correct:

```cmd
dir
```

You should see folders named `environments` and `modules`.

## Step 2: Check AWS CLI

Check that AWS CLI is installed:

```cmd
aws --version
```

Check that Terraform is installed:

```cmd
terraform version
```

If either command is not recognized, install that tool and reopen Command
Prompt before continuing.

## Step 3: Configure AWS credentials

Configure a named profile:

```cmd
aws configure --profile terraform-dev
```

Enter the AWS access key, secret key, `ap-south-1` as the region, and `json` as
the output. Do not add credentials to Terraform files or `terraform.tfvars`.

Select the profile for this Command Prompt session:

```cmd
set AWS_PROFILE=terraform-dev
aws sts get-caller-identity
```

The final command should show the AWS account ID, account ARN, and user/role
ARN. If it reports expired or missing credentials, run `aws configure
--profile terraform-dev` again.

## Step 4: Review QA values

Open the QA values:

```cmd
notepad environments\qa\terraform.tfvars
```

The file should contain:

```hcl
project_name = "terraform-aws-infra"
environment  = "qa"
aws_region   = "ap-south-1"

instance_type        = "t3.micro"
vpc_cidr             = "10.1.0.0/16"
public_subnet_cidr   = "10.1.1.0/24"
public_subnet_cidr_2 = "10.1.2.0/24"
private_subnet_cidrs = ["10.1.101.0/24", "10.1.102.0/24"]
allowed_cidr_blocks  = ["0.0.0.0/0"]

enable_alb         = true
enable_rds         = true
enable_elasticache = true
```

These values give QA a distinct `10.1.0.0/16` network and `t3.micro` EC2
instance. ALB, RDS, and Redis are enabled for the complete-stack test.

## Step 5: Format Terraform files

This only changes formatting. It does not contact AWS:

```cmd
terraform fmt -recursive
```

Review the Command Prompt output. Files changed by formatting are listed.

## Step 6: Initialize QA

Initialize providers and reusable modules for the QA environment:

```cmd
terraform -chdir=environments\qa init
```

What this does:

- Reads the provider requirement.
- Downloads the AWS provider if needed.
- Loads modules located under `modules/`.
- Creates a local `.terraform` folder and provider lock file.

Continue only after this reports `Terraform has been successfully initialized!`.

## Step 7: Validate QA

```cmd
terraform -chdir=environments\qa validate
```

What this does:

- Checks Terraform syntax.
- Checks argument names and types.
- Checks module input and output connections.

Expected result:

```text
Success! The configuration is valid.
```

If validation fails, stop and fix the error before planning.

## Step 8: Create the QA plan

```cmd
terraform -chdir=environments\qa plan
```

What this does:

- Reads `terraform.tfvars`.
- Refreshes matching remote resources, if any.
- Shows exactly what Terraform would add, change, or destroy.
- Does not create or modify AWS resources.

For a first, un-deployed QA environment, the plan should add the base VPC,
subnets, internet gateway, routes, security group, IAM role/profile/policy, and
EC2 instance.

Stop when the plan asks for no input. Do not enter AWS credentials at a
Terraform prompt. Variable prompts usually mean the wrong working directory or
a missing tfvars entry.

## Step 9: Inspect the plan

Look for:

- `Plan: ... to add`
- `0 to change`
- `0 to destroy`
- QA tags and names
- QA CIDRs
- `ap-south-1`

If the plan contains `destroy`, stop and review why. Do not apply until the
plan is expected.

## Test QA optional ALB

First save the QA tfvars file with this only as enabled:

```hcl
enable_alb         = true
enable_rds         = false
enable_elasticache = false
```

Then run:

```cmd
terraform -chdir=environments\qa validate
terraform -chdir=environments\qa plan
```

The plan adds an application load balancer, ALB security group, listener,
target group, and target registration. With ALB enabled, EC2 port 5000 is
restricted to traffic from the ALB security group instead of direct public
traffic.

Set all three flags back to `false` after checking the ALB plan.

## Test QA optional RDS

Set only RDS enabled:

```hcl
enable_alb         = false
enable_rds         = true
enable_elasticache = false
```

Run:

```cmd
terraform -chdir=environments\qa validate
terraform -chdir=environments\qa plan
```

The plan adds a private PostgreSQL subnet group, RDS security group, and RDS
instance. RDS asks AWS to manage the master password in Secrets Manager. RDS
remains private and accepts port 5432 only from the EC2 security group.

Set all three flags back to `false` after checking the RDS plan.

## Test QA optional Redis

Set only Redis enabled:

```hcl
enable_alb         = false
enable_rds         = false
enable_elasticache = true
```

Run:

```cmd
terraform -chdir=environments\qa validate
terraform -chdir=environments\qa plan
```

The plan adds an ElastiCache subnet group, Redis security group, and one
`cache.t3.micro` Redis node in private subnets. It accepts port 6379 only from
the EC2 security group.

Set all three flags back to `false` after checking the Redis plan.

## QA AWS Console view after an apply

This section is for later, after you intentionally run `terraform apply`.
Because this guide is plan-only, the resources do not currently exist.

In the AWS Console:

1. Select `ap-south-1`.
2. Open `VPC`, and find the VPC with the `terraform-aws-infra-qa-vpc` name.
3. Open `EC2 -> Instances`, and find the instance tagged
   `terraform-aws-infra-qa-instance`.
4. Check that it is running and has the private/public networking expected for
   your security settings.
5. Open `Systems Manager -> Fleet Manager` or `Managed nodes`.
6. Check that the instance is `Online` before starting a session.

If ALB is enabled later, also check `EC2 -> Load Balancers` and
`EC2 -> Target Groups`.
If RDS is enabled later, check `RDS -> Databases`.
If Redis is enabled later, check `ElastiCache -> Redis`.

## Apply or cleanup later

To apply manually later:

```cmd
terraform -chdir=environments\qa apply
```

Review the plan and type `yes` only if you deliberately want to create QA
resources.

To remove manually applied QA resources:

```cmd
terraform -chdir=environments\qa destroy
```

Review the destroy plan and type `yes` only if you deliberately want to delete
the QA resources.
