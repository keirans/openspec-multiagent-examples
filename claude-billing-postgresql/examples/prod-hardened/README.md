# Example: Production Hardened

## Overview

Demonstrates a fully hardened production PostgreSQL configuration with all platform security features explicitly enabled. Each enabled feature is documented inline with its purpose.

**Enabled features:**
- **Multi-AZ**: Standby instance in a second AZ — automatic failover in ~1-2 minutes on primary failure
- **Deletion protection**: Prevents Terraform or console `destroy` without first disabling the flag — guards against accidental data loss
- **No skip final snapshot**: A final DB snapshot is taken automatically before any destroy operation
- **Backup retention (7 days)**: 7 daily automated backups retained, enabling point-in-time recovery (PITR)
- **Performance Insights**: Query-level performance analysis with 7-day retention, encrypted with the same KMS key
- **Enhanced monitoring (60s)**: OS-level metrics (CPU, memory, I/O) streamed to CloudWatch every 60 seconds via an IAM role
- **Storage autoscaling**: RDS grows storage automatically up to `max_allocated_storage` when usage exceeds 10%
- **Encryption at rest**: All storage encrypted with a customer-managed KMS key
- **Encryption in transit**: SSL enforced via `rds.force_ssl = 1` parameter group setting

## Prerequisites

- A VPC tagged with `vpc_name`, with subnets tagged `Tier = "data"` in at least two AZs
- A customer-managed KMS key accessible via `kms_key_alias`
- An S3 bucket named `log_bucket_name`
- An IAM role named `monitoring_role_name` with the `AmazonRDSEnhancedMonitoringRole` policy

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with production values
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
| `kms_key_alias` | KMS key alias for encryption | `string` | yes |
| `log_bucket_name` | S3 bucket name for log exports | `string` | yes |
| `monitoring_role_name` | IAM role name for enhanced monitoring | `string` | yes |
| `instance_class` | RDS instance class | `string` | no (default: `db.r6g.large`) |
| `allocated_storage` | Initial storage in GiB | `number` | no (default: 100) |
| `max_allocated_storage` | Max autoscaling storage in GiB | `number` | no (default: 500) |
| `db_name` | Name of the initial database | `string` | yes |
| `username` | Master database username | `string` | yes |
| `app_security_group_ids` | Security group IDs needing access | `list(string)` | no |
| `tags` | Additional resource tags | `map(string)` | no |

## Outputs

| Name | Description |
|------|-------------|
| `db_instance_id` | RDS instance identifier |
| `db_instance_endpoint` | Connection endpoint (host:port) |
| `db_instance_port` | Database port (5432) |
| `security_group_id` | Security group ID of the RDS instance |
