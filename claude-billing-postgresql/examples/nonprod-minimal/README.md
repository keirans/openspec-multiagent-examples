# Example: Non-Production Minimal

## Overview

Demonstrates the minimum viable configuration for a Non-Production PostgreSQL database using the composite module. Uses `environment = "nonprod"` which applies safe development defaults: no Multi-AZ, no deletion protection, skip final snapshot on destroy, and 1-day backup retention.

## Prerequisites

The following platform-provided resources must exist before running this example:

- A VPC tagged with the name specified by `vpc_name`
- Subnets within that VPC tagged with `Tier = "data"` in at least two AZs
- A KMS key accessible via the alias specified by `kms_key_alias`
- An S3 bucket named by `log_bucket_name`

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your environment values
terraform init
terraform plan
terraform apply
```

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `app_name` | Application alias for resource naming | `string` | yes |
| `identifier` | Unique build identifier | `string` | yes |
| `vpc_name` | Name tag of the target VPC | `string` | yes |
| `kms_key_alias` | KMS key alias for RDS encryption | `string` | yes |
| `log_bucket_name` | S3 bucket name for RDS log exports | `string` | yes |
| `db_name` | Name of the initial database | `string` | yes |
| `username` | Master database username | `string` | yes |
| `app_security_group_ids` | Security group IDs needing database access | `list(string)` | no |
| `tags` | Additional resource tags | `map(string)` | no |

## Outputs

| Name | Description |
|------|-------------|
| `db_instance_id` | RDS instance identifier |
| `db_instance_endpoint` | Connection endpoint (host:port) |
| `db_instance_port` | Database port (5432) |
| `security_group_id` | Security group ID of the RDS instance |
