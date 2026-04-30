# Example: Read Replica

## Overview

Demonstrates provisioning an RDS PostgreSQL read replica from an existing primary instance. The replica inherits engine version, username, password, and database name from the source; only networking, instance class, and storage need to be specified separately.

**Use cases for read replicas:**
- Offloading read-heavy reporting queries from the primary
- Enabling read scaling for high-traffic applications
- Cross-AZ read distribution

## Primary/Replica Relationship

| Attribute | Primary | Replica |
|-----------|---------|---------|
| `engine`, `username`, `db_name`, `password` | Set on primary | Inherited from primary |
| `instance_class` | Independent | Independent (can be smaller) |
| `allocated_storage` | Set on primary | Must be >= primary |
| `kms_key_id` | Encrypts primary | Must match primary |
| Security group | Own SG | Own SG |

## Prerequisites

- A running primary RDS PostgreSQL instance — note its ARN for `primary_db_instance_arn`
- Subnets in the same VPC tagged `Tier = "data"` in at least two AZs
- The same KMS key used on the primary (cross-key replication is not supported)
- IAM permissions: `rds:CreateDBInstanceReadReplica`

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
# Set primary_db_instance_arn to your primary instance ARN
terraform init
terraform plan
terraform apply
```

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `app_name` | Application alias | `string` | yes |
| `environment` | nonprod or prod | `string` | yes |
| `identifier` | Primary build identifier | `string` | yes |
| `vpc_name` | VPC Name tag | `string` | yes |
| `kms_key_alias` | KMS key alias (must match primary) | `string` | yes |
| `log_bucket_name` | S3 log bucket name | `string` | yes |
| `primary_db_instance_arn` | ARN of the primary RDS instance | `string` | yes |
| `engine_version` | Engine version (must match primary) | `string` | no |
| `replica_instance_class` | Instance class for replica | `string` | no |
| `allocated_storage` | Storage GiB (>= primary) | `number` | no |
| `app_security_group_ids` | Security group IDs for replica access | `list(string)` | no |
| `tags` | Resource tags | `map(string)` | no |

## Outputs

| Name | Description |
|------|-------------|
| `replica_instance_id` | Read replica RDS identifier |
| `replica_endpoint` | Read replica connection endpoint |
