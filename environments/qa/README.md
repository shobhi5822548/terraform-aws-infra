# QA environment

QA is wired to the base VPC, security-group, IAM, and EC2 modules. Optional ALB,
RDS, and ElastiCache modules are disabled by default. Configuration is ready
for manual testing but has **not** been applied.

- Region: `ap-south-1`
- VPC CIDR: `10.1.0.0/16`
- EC2 type: `t3.micro`

From the repository root, initialize, validate, and inspect the plan:

```powershell
terraform -chdir=environments\qa init
terraform -chdir=environments\qa validate
terraform -chdir=environments\qa plan
```

Do not apply until you have reviewed the plan and chosen to create QA resources.
See the [environment guide](../README.md) for AWS profile setup, optional
service testing, console checks, and cleanup.
