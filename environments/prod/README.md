# Production environment

Production is wired to the base VPC, security-group, IAM, and EC2 modules.
Optional ALB, RDS, and ElastiCache modules are disabled by default.
Configuration is ready for review but has **not** been applied.

- Region: `ap-south-1`
- VPC CIDR: `10.100.0.0/16`
- EC2 type: `t3.large`
- Direct app ingress is closed until an ALB is enabled; SSH remains closed.
- RDS settings, if enabled: Multi-AZ, deletion protection, seven-day backups,
  and a final snapshot

Before any production deployment, configure secure remote state and locking,
restrict public access, review costs, and ensure the ALB uses HTTPS. From the
repository root, inspect the configuration without applying:

```powershell
terraform -chdir=environments\prod init
terraform -chdir=environments\prod validate
terraform -chdir=environments\prod plan
```

Do not apply production resources until the plan and production security
settings have been reviewed. See the [environment guide](../README.md) for the
shared workflow and optional-service details.
