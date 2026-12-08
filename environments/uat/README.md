# UAT environment

**Status: scaffold only; not ready to deploy.** `main.tf` does not call the
Terraform modules, and this folder does not yet have the provider, variable,
version, or output configuration needed for the dev stack. Its tfvars file
alone does not create resources.

Before deploying UAT, add and review its module composition and environment
configuration. Then follow the shared
[environment deployment guide](../README.md), replacing `dev` with `uat` in
commands. The configured region is `us-east-1`.

Do not run `terraform apply` here until UAT has been wired and its plan reviewed.
