# PostgreSQL Composite Module

The recommended entry point for provisioning a PostgreSQL database on this platform. Resolves all platform-provided resources (VPC, subnets, KMS key, S3 log bucket, IAM monitoring role) via data sources and delegates resource creation to the [component module](../component/).

## Usage

```hcl
module "postgresql" {
  source = "./modules/postgresql/composite"

  # Naming
  app_name       = "sqd"
  component_name = "db"
  environment    = "nonprod"
  identifier     = "feat-123"

  # Platform resource lookups
  vpc_name           = "platform-nonprod-vpc"
  subnet_filter_tags = { Tier = "data" }
  kms_key_alias      = "alias/platform-rds-nonprod"
  log_bucket_name    = "platform-rds-logs-nonprod"

  # Engine
  engine_version    = "15.4"
  instance_class    = "db.t3.micro"
  allocated_storage = 20

  # Database
  db_name  = "appdb"
  username = "dbadmin"

  # Networking
  ingress_security_group_ids = ["sg-0123456789abcdef0"]

  tags = { Team = "platform" }
}
```

## Inputs

### Platform Lookup Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `vpc_name` | VPC Name tag | `string` | yes |
| `subnet_filter_tags` | Additional subnet filter tags | `map(string)` | no |
| `kms_key_alias` | KMS key alias (e.g. alias/platform-rds) | `string` | yes |
| `log_bucket_name` | S3 log bucket name | `string` | yes |
| `monitoring_role_name` | IAM role name for enhanced monitoring | `string` | no |

### Naming

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `app_name` | Application alias | `string` | yes |
| `component_name` | Component alias | `string` | yes |
| `environment` | `nonprod` or `prod` | `string` | yes |
| `identifier` | Build identifier | `string` | yes |

### Engine and Storage

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `engine_version` | PostgreSQL version (e.g. 15.4) | `string` | yes |
| `instance_class` | RDS instance class | `string` | yes |
| `allocated_storage` | Initial storage in GiB | `number` | yes |
| `max_allocated_storage` | Max autoscaling storage (0=off) | `number` | no |

### Database Credentials

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `db_name` | Initial database name | `string` | no |
| `username` | Master username | `string` | no |
| `password` | Master password (null → Secrets Manager) | `string` (sensitive) | no |

### Networking

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `ingress_cidr_blocks` | Allowed ingress CIDRs | `list(string)` | no |
| `ingress_security_group_ids` | Allowed ingress SG IDs | `list(string)` | no |

### Environment Overrides

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `multi_az` | Override Multi-AZ | `bool` | env default |
| `deletion_protection` | Override deletion protection | `bool` | env default |
| `skip_final_snapshot` | Override skip final snapshot | `bool` | env default |
| `backup_retention_period` | Override backup retention (days) | `number` | env default |
| `performance_insights_enabled` | Override Performance Insights | `bool` | env default |
| `monitoring_interval` | Enhanced monitoring interval (s) | `number` | env default |
| `backup_window` | Daily backup window | `string` | `03:00-04:00` |
| `maintenance_window` | Weekly maintenance window | `string` | `sun:05:00-sun:06:00` |
| `replicate_source_db` | Source DB ARN for read replica | `string` | `""` |
| `parameters` | Custom PostgreSQL parameters | `map(string)` | `{}` |
| `tags` | Additional resource tags | `map(string)` | `{}` |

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
