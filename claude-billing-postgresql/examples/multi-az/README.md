# Example: Multi-AZ (Nonprod Override)

## Overview

Demonstrates enabling Multi-AZ on a Non-Production database to validate high-availability behaviour before promoting to production. The `nonprod` environment default is `multi_az = false`; this example explicitly overrides it with `multi_az = true`.

**When to use Multi-AZ in nonprod:**
- Testing application failover logic (connection retry, connection pooling)
- Validating RTO targets without risking production data
- Simulating maintenance window reboot behaviour

Multi-AZ is always enabled by default in `prod` — no override is needed there.

## Prerequisites

- A VPC tagged with `vpc_name`, with subnets tagged `Tier = "data"` in **at least two AZs** (required for Multi-AZ)
- A KMS key accessible via `kms_key_alias`
- An S3 bucket named `log_bucket_name`

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `app_name` | Application alias | `string` | yes |
| `identifier` | Unique build identifier | `string` | yes |
| `vpc_name` | VPC Name tag | `string` | yes |
| `kms_key_alias` | KMS key alias | `string` | yes |
| `log_bucket_name` | S3 log bucket name | `string` | yes |
| `db_name` | Initial database name | `string` | yes |
| `username` | Master username | `string` | yes |
| `app_security_group_ids` | Security group IDs | `list(string)` | no |
| `tags` | Resource tags | `map(string)` | no |

## Outputs

| Name | Description |
|------|-------------|
| `db_instance_id` | RDS instance identifier |
| `db_instance_endpoint` | Connection endpoint |
