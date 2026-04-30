# AWS PostgreSQL Component Module

This module deploys a standardized AWS RDS PostgreSQL instance following the platform's security and naming standards.

## Features

- **Encryption at Rest**: Always enabled using a provided KMS key.
- **Naming Taxonomy**: Enforces `<app>-<component>-<env>-<id>` naming.
- **Environment Logic**: 
  - `prd`: Multi-AZ enabled, final snapshots enabled.
  - Non-prod: Multi-AZ disabled, final snapshots skipped.
- **Security**: Creates a dedicated security group for the database.

## Usage

```hcl
module "postgresql" {
  source = "path/to/module"

  appname        = "my-app"
  component_name = "db"
  environment    = "dev"
  identifier     = "v1"

  instance_class  = "db.t3.medium"
  master_password = var.db_password
  
  vpc_id     = "vpc-123"
  subnet_ids = ["subnet-1", "subnet-2"]
  kms_key_id = "arn:aws:kms:..."
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.6.0 |
| aws | ~> 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| appname | Application alias | string | n/a | yes |
| component_name | Cloud component alias | string | n/a | yes |
| environment | Service tier (dev, uat, prd, tst) | string | n/a | yes |
| identifier | Unique build ID | string | n/a | yes |
| instance_class | RDS instance class | string | n/a | yes |
| master_password | Master password | string | n/a | yes |
| vpc_id | VPC ID | string | n/a | yes |
| subnet_ids | List of subnet IDs | list(string) | n/a | yes |
| kms_key_id | KMS key ID | string | n/a | yes |
| ... | ... | ... | ... | ... |

## Outputs

| Name | Description |
|------|-------------|
| db_instance_endpoint | Connection endpoint |
| db_instance_identifier | RDS identifier |
| security_group_id | Security group ID |
