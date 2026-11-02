# Portafuse Infrastructure

Terraform configuration for Portafuse on AWS.

Region: ap-south-1

## Directories

- bootstrap: Terraform state-storage infrastructure
- environments/dev: Development infrastructure
- modules: Reusable infrastructure modules

Existing resources are tracked through the configured S3 backends.
Keep the backend bucket and state keys unchanged.

Commit .terraform.lock.hcl.
Do not commit Terraform state, saved plans, credentials, or database backups.
