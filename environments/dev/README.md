# Development environment

This is the development environment. The base stack creates a VPC, two public
subnets, two isolated private subnets, an internet gateway and routes, security
group, EC2 IAM role/profile, and an Amazon Linux EC2 instance running the Flask
app from `modules/ec2/userdata.sh`.

ALB, RDS, and ElastiCache are currently enabled in `terraform.tfvars` for the
complete-stack test. Set `enable_alb`, `enable_rds`, or `enable_elasticache`
to `false` individually if you want to exclude that service from a plan.

## Before starting

- Install Terraform and AWS CLI v2.
- Configure AWS credentials for an account authorized to create the listed
  resources. Verify the identity with `aws sts get-caller-identity`.
- To create/use a named AWS CLI profile in PowerShell:

  ```powershell
  aws configure --profile terraform-dev
  $env:AWS_PROFILE = "terraform-dev"
  aws sts get-caller-identity
  ```

  Enter credentials only in the AWS CLI prompts, not in Terraform files or
  tfvars.
- The configured AWS region is `ap-south-1`.
- The security group allows port 5000 from
  `allowed_cidr_blocks` in `terraform.tfvars` (currently `0.0.0.0/0`). This
  makes the demo endpoint publicly reachable. SSH is closed by default; use
  Systems Manager instead.
- Applying creates billable AWS resources. Review the plan before applying.

## Deploy from PowerShell

Run these commands from the repository root. Terraform loads this folder's
`terraform.tfvars` because the environment folder is its working directory.

```powershell
terraform -chdir=environments\dev init
terraform fmt -recursive
terraform -chdir=environments\dev validate
terraform -chdir=environments\dev plan
```

With all three optional services enabled, a first deployment also creates the
ALB, target group/listener, RDS database, and ElastiCache Redis cluster. If the
stack is already applied and unchanged, `plan` should report **No changes**.

Terraform automatically loads this folder's `terraform.tfvars`, so no variable
values should be requested with the checked-in configuration. If Terraform
prompts for `var.environment` or another required variable, stop and check that
you ran the command with `-chdir=environments\dev`. Do not enter AWS credentials
as Terraform variables.

If the plan is correct, deploy:

```powershell
terraform -chdir=environments\dev apply
```

Terraform shows the plan again. Type `yes` only if its changes are expected;
otherwise type `no` or press Ctrl+C. Then read the outputs:

```powershell
terraform -chdir=environments\dev output
$instanceId = terraform -chdir=environments\dev output -raw instance_id
$publicIp = terraform -chdir=environments\dev output -raw public_ip
```

## Verify from the terminal

Check the EC2 state, public IP, and subnet:

```powershell
aws ec2 describe-instances `
  --region ap-south-1 `
  --instance-ids $instanceId `
  --query "Reservations[0].Instances[0].[State.Name,PublicIpAddress,SubnetId]" `
  --output table
```

Check that Systems Manager has registered the instance:

```powershell
aws ssm describe-instance-information `
  --region ap-south-1 `
  --filters "Key=InstanceIds,Values=$instanceId" `
  --query "InstanceInformationList[0].[PingStatus,PlatformName]" `
  --output table
```

Test the Flask page after user data has finished:

```powershell
(Invoke-WebRequest "http://${publicIp}:5000").Content
```

Expected response:

```text
Terraform Modular Project Running
```

For a shell on the instance, use Session Manager (AWS CLI v2 and the Session
Manager plugin are required):

```powershell
aws ssm start-session --region ap-south-1 --target $instanceId
```

In the session, verify the service and local endpoint:

```bash
sudo systemctl is-active terraform-modular-app
curl -fsS http://127.0.0.1:5000/
```

## Verify in the AWS Console

1. Open the AWS Console and select **Asia Pacific (Mumbai) / `ap-south-1`**.
2. In **EC2 → Instances**, search for the instance ID from Terraform output.
   Confirm **Running**, both status checks passed, and the public IP matches
   `terraform output -raw public_ip`.
3. Open the instance details and check its subnet, security group, and IAM
   instance profile.
4. In **VPC**, inspect both public subnets, both private subnets, the attached
   internet gateway, and the public route table's `0.0.0.0/0` route.
5. In **EC2 → Security Groups**, confirm TCP port 5000 is allowed from the
   configured CIDRs and port 22 is not open by default.
6. In **Systems Manager → Fleet Manager** or **Managed nodes**, wait for the
   instance to show **Online**. Use **Start terminal session** to run the
   systemd and curl checks above.
7. Open `http://<public-ip>:5000` in a browser. Use the `public_ip` Terraform
   output for the address.

## Clean up

Destroy the development environment when it is no longer needed to avoid
ongoing charges:

```powershell
terraform -chdir=environments\dev destroy
```

Review the destroy plan and confirm only if you intend to remove the dev
resources.
