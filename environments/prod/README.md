# Production environment

**Status: scaffold only; not ready to deploy.** `main.tf` does not call the
Terraform modules, and this folder does not yet have the provider, variable,
version, or output configuration needed for the dev stack. Its tfvars file
alone does not create resources.

Before deploying production, add and review its module composition and
environment configuration. Configure a secure remote state backend with state
locking before the first production plan. Then follow the shared
[environment deployment guide](../README.md), replacing `dev` with `prod` in
commands. The configured region is `ap-south-1`.

Do not run `terraform apply` here until the production configuration, backend,
and plan have been reviewed.
