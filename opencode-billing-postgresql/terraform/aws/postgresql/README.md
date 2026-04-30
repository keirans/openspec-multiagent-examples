# AWS PostgreSQL Terraform Module

Terraform module for provisioning AWS RDS PostgreSQL instances with support for Non-Production and Production environments.

## Usage

### Non-Production (dev, uat)

```hcl
module "postgresql" {
  source = "./composite"

  appname         = "billing"
  component_name  = "db"
  environment    = "dev"
  identifier     = "bld-001"

  vpc_id         = "vpc-0123456789abcdef0"

  database_name      = "billing_dev"
  allocated_storage = 20

  engine_version = "15.4"

  master_username = "postgres"
  master_password = "change-me"

  tags = {
    Project = "billing"
  }
}
```

### Production

```hcl
module "postgresql" {
  source = "./composite"

  appname         = "billing"
  component_name  = "db"
  environment    = "prd"
  identifier     = "bld-001"

  vpc_id         = "vpc-0123456789abcdef0"

  instance_class = "db.r6g.large"

  allocated_storage      = 100
  max_allocated_storage = 500

  multi_az = true

  encrypt_at_rest    = true
  kms_key_id         = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  encrypt_in_transit = true
  iam_authentication = true

  deletion_protection = true
  skip_final_snapshot = false

  master_username = "postgres"
  master_password = "change-me"

  tags = {
    Project = "billing"
  }
}
```

## Module Structure

- `component/` - Child module with all RDS resources
- `composite/` - Parent module with data lookups and provider integration

## Environment Defaults

| Environment | Instance Class | Multi-AZ | Encryption |
|-------------|----------------|----------|------------|
| dev         | db.t3.micro    | No       | No         |
| uat         | db.t3.small   | No       | No         |
| prd         | db.r6g.large  | Yes      | Yes        |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| appname | Application name | string | - | Yes |
| component_name | Component name | string | db | Yes |
| environment | Environment (dev, uat, tst, prd) | string | - | Yes |
| vpc_id | VPC ID | string | - | Yes |
| subnet_ids | Database subnet IDs | list(string) | - | Yes |
| database_name | Database name | string | null | No |
| instance_class | DB instance class | string | null | No |
| allocated_storage | Allocated storage in GB | number | 20 | No |
| max_allocated_storage | Max allocated storage in GB | number | 100 | No |
| engine_version | PostgreSQL version | string | 15.4 | No |
| multi_az | Enable Multi-AZ | bool | false | No |
| encrypt_at_rest | Enable encryption at rest | bool | false | No |
| encrypt_in_transit | Require SSL/TLS | bool | false | No |
| iam_authentication | Enable IAM auth | bool | false | No |
| enable_query_log | Enable query logging | bool | false | No |
| enable_performance_insights | Enable Performance Insights | bool | false | No |
| backup_retention_days | Backup retention | number | 1 | No |
| deletion_protection | Enable deletion protection | bool | false | No |

## Outputs

| Name | Description |
|------|-------------|
| db_instance_id | RDS instance ID |
| db_instance_endpoint | Instance endpoint |
| db_instance_address | Instance address |
| db_instance_port | Instance port |
| db_subnet_group_name | DB subnet group name |
| db_security_group_id | Security group ID |
| db_parameter_group_name | Parameter group name |

## Testing

```bash
terraform test
```

## Examples

See `examples/` directory for full configurations:
- `dev/` - Development environment
- `uat/` - User acceptance testing
- `prod/` - Production environment