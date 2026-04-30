# Example: Custom Parameter Group

## Overview

Demonstrates supplying a custom PostgreSQL parameter map to tune database settings for performance. The module merges caller-supplied parameters with the platform default (`rds.force_ssl = 1`) — the SSL parameter is always enforced and cannot be overridden.

## Parameters Used

| Parameter | Value | Effect |
|-----------|-------|--------|
| `work_mem` | `65536` (64 MiB) | Memory per sort/hash operation. Higher values speed up complex queries but multiply across concurrent connections. |
| `shared_buffers` | `524288` (4 GiB in 8 kB pages) | Shared memory buffer pool. Typically set to ~25% of instance RAM. |
| `log_min_duration_statement` | `1000` ms | Logs any query exceeding 1 second. Set to `-1` to disable, `0` to log all queries. |
| `log_connections` | `1` | Logs each new connection for audit purposes. |
| `checkpoint_completion_target` | `0.9` | Spreads WAL writes over 90% of the checkpoint interval to reduce I/O spikes. |
| `random_page_cost` | `1.1` | Lower cost estimate for random I/O on gp3 SSDs vs. the default `4.0` for spinning disks. Improves index selection. |

## Prerequisites

- A VPC tagged with `vpc_name`, with subnets tagged `Tier = "data"` in at least two AZs
- A KMS key accessible via `kms_key_alias`
- An S3 bucket named `log_bucket_name`

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

**Note:** Changing parameter group settings may require an instance reboot. Check the `apply_method` for each parameter in the AWS documentation — some take effect immediately, others require a reboot.

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `app_name` | Application alias | `string` | yes |
| `environment` | nonprod or prod | `string` | yes |
| `identifier` | Unique build identifier | `string` | yes |
| `vpc_name` | VPC Name tag | `string` | yes |
| `kms_key_alias` | KMS key alias | `string` | yes |
| `log_bucket_name` | S3 log bucket name | `string` | yes |
| `instance_class` | RDS instance class | `string` | no |
| `allocated_storage` | Storage in GiB | `number` | no |
| `db_name` | Initial database name | `string` | yes |
| `username` | Master username | `string` | yes |
| `app_security_group_ids` | Security group IDs | `list(string)` | no |
| `tags` | Resource tags | `map(string)` | no |

## Outputs

| Name | Description |
|------|-------------|
| `db_instance_id` | RDS instance identifier |
| `db_instance_endpoint` | Connection endpoint |
| `parameter_group_id` | DB parameter group ID |
