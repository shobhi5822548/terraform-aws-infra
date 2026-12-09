# UAT environment

UAT is wired to the base VPC, security-group, IAM, and EC2 modules. Optional
ALB, RDS, and ElastiCache modules are disabled by default. Configuration is
ready for manual testing but has **not** been applied.

- Region: `ap-south-1`
- VPC CIDR: `10.2.0.0/16`
- EC2 type: `t3.small`

From the repository root, initialize, validate, and inspect the plan:

```powershell
terraform -chdir=environments\uat init
terraform -chdir=environments\uat validate
terraform -chdir=environments\uat plan
```

Do not apply until you have reviewed the plan and chosen to create UAT
resources. See the [environment guide](../README.md) for AWS profile setup,
optional service testing, console checks, and cleanup.
