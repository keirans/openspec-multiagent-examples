# PostgreSQL Component Module

> **Do not call this module directly.** Use the [composite module](../composite/) which resolves platform resources (VPC, subnets, KMS key, S3 bucket) and delegates to this module. Direct use requires supplying resolved IDs for every platform resource.

## What It Does

Provisions all RDS PostgreSQL AWS resources:

- `aws_db_subnet_group.subnet_group`
- `aws_db_parameter_group.parameter_group` — always includes `rds.force_ssl = 1`
- `aws_security_group.postgresql`
- `aws_vpc_security_group_ingress_rule.postgresql_cidr` (one per ingress CIDR)
- `aws_vpc_security_group_ingress_rule.postgresql_sg` (one per ingress SG)
- `aws_vpc_security_group_egress_rule.postgresql_all`
- `aws_db_instance.postgresql`

**No data sources.** All values are received as explicit input variables.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `app_name` | Application alias for naming | `string` | — | yes |
| `component_name` | Component alias for naming | `string` | — | yes |
| `environment` | `nonprod` or `prod` | `string` | — | yes |
| `identifier` | Build identifier | `string` | — | yes |
| `engine_version` | PostgreSQL version (e.g. 15.4) | `string` | — | yes |
| `instance_class` | RDS instance class | `string` | — | yes |
| `allocated_storage` | Storage in GiB | `number` | — | yes |
| `subnet_ids` | Subnet IDs for DB subnet group | `list(string)` | — | yes |
| `vpc_id` | VPC ID for security group | `string` | — | yes |
| `kms_key_id` | KMS key ARN for encryption | `string` | — | yes |
| `db_name` | Initial database name | `string` | `""` | no |
| `username` | Master username | `string` | `""` | no |
| `password` | Master password (null → Secrets Manager) | `string` | `null` | no |
| `ingress_cidr_blocks` | Allowed ingress CIDRs | `list(string)` | `[]` | no |
| `ingress_security_group_ids` | Allowed ingress SG IDs | `list(string)` | `[]` | no |
| `parameters` | Custom PostgreSQL parameters | `map(string)` | `{}` | no |
| `multi_az` | Override Multi-AZ | `bool` | env default | no |
| `deletion_protection` | Override deletion protection | `bool` | env default | no |
| `skip_final_snapshot` | Override final snapshot | `bool` | env default | no |
| `backup_retention_period` | Override backup retention (days) | `number` | env default | no |
| `performance_insights_enabled` | Override Performance Insights | `bool` | env default | no |
| `monitoring_interval` | Enhanced monitoring interval (s) | `number` | env default | no |
| `monitoring_role_arn` | IAM role ARN for monitoring | `string` | `""` | no |
| `max_allocated_storage` | Max autoscaling storage (0=off) | `number` | `0` | no |
| `backup_window` | Daily backup window (UTC) | `string` | `03:00-04:00` | no |
| `maintenance_window` | Weekly maintenance window | `string` | `sun:05:00-sun:06:00` | no |
| `replicate_source_db` | Source DB ARN for read replica | `string` | `""` | no |
| `tags` | Additional resource tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `db_instance_id` | RDS instance identifier |
| `db_instance_arn` | RDS instance ARN |
| `db_instance_endpoint` | Connection endpoint (host:port) |
| `db_instance_port` | Database port |
| `db_subnet_group_id` | DB subnet group identifier |
| `security_group_id` | Security group ID |
| `parameter_group_id` | Parameter group identifier |

## Environment Defaults

| Setting | nonprod | prod |
|---------|---------|------|
| `multi_az` | `false` | `true` |
| `deletion_protection` | `false` | `true` |
| `skip_final_snapshot` | `true` | `false` |
| `backup_retention_period` | `1` | `7` |
| `monitoring_interval` | `0` | `60` |
| `performance_insights_enabled` | `false` | `true` |
