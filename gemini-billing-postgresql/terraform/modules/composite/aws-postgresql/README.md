# AWS PostgreSQL Composite Module

This composite module orchestrates the deployment of an AWS RDS PostgreSQL instance by performing necessary platform data lookups and passing them to the component module.

## Features

- **Automated Lookups**: Finds VPC, Database Subnets, and KMS keys based on provided aliases.
- **Architecture**: Follows the parent-level orchestration pattern.

## Usage

```hcl
module "rds_postgresql" {
  source = "path/to/composite"

  appname        = "billing"
  component_name = "db"
  environment    = "dev"
  identifier     = "v1"

  instance_class  = "db.t3.medium"
  master_password = var.db_password

  vpc_name      = "main-vpc"
  kms_key_alias = "billing-key"
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| vpc_name | Name of the VPC to lookup | string | n/a | yes |
| kms_key_alias | Alias of the KMS key | string | n/a | yes |
| ... | ... | ... | ... | ... |
