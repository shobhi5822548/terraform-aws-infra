# Modular EC2 Flask deployment

The development environment composes the VPC, security-group, IAM, and EC2
modules. The EC2 user data installs Flask and runs it as a systemd service on
port 5000.

Run Terraform from `environments/dev`:

```powershell
Set-Location environments\dev
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

The development security group currently permits port 5000 from the CIDRs in
`terraform.tfvars`. SSH is closed by default; use Systems Manager or set
`ssh_cidr_blocks` to a trusted CIDR. Review the plan before applying. State is
local unless a backend is configured.
