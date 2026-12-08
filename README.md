# Terraform AWS Infrastructure

This repository contains reusable Terraform modules and separate environment
folders. Start with the [environment deployment guide](environments/README.md).

The `dev` environment is currently wired to the VPC, security-group, IAM, and
EC2 modules and deploys a Flask application. QA, UAT, and production are
scaffolds only; see their environment guides before attempting a deployment.

The development guide explains terminal commands, AWS Console checks, SSM
verification, and cleanup: [environments/dev/README.md](environments/dev/README.md).
