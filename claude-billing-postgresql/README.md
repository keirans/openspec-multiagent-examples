# AWS RDS PostgreSQL Terraform Module

Reusable, environment-aware Terraform module for AWS RDS PostgreSQL. Implements the platform Composite/Component pattern, enforces security controls (encryption at rest/transit, SSL), and ships with native `terraform test` unit tests and five example configurations.

## Architecture

```
billing-postgresql/
├── modules/
│   └── postgresql/
│       ├── composite/     ← Entry point for consumers (resolves platform resources)
│       └── component/     ← Provisions RDS resources (no data sources)
├── tests/                 ← terraform test unit tests (mock_provider, no AWS needed)
└── examples/
    ├── nonprod-minimal/   ← Minimum viable nonprod setup
    ├── prod-hardened/     ← Full production security configuration
    ├── multi-az/          ← Multi-AZ override for nonprod HA testing
    ├── read-replica/      ← Read replica from an existing primary
    └── custom-parameters/ ← Custom PostgreSQL parameter tuning
```

### Composite/Component Pattern

```
Caller → composite module
           ├── data "aws_vpc"        (resolves VPC from Name tag)
           ├── data "aws_subnets"    (resolves subnets by VPC + tag filter)
           ├── data "aws_kms_key"    (resolves KMS key by alias)
           ├── data "aws_s3_bucket"  (resolves log bucket by name)
           ├── data "aws_iam_role"   (resolves monitoring role when enabled)
           └── module "postgresql" → component module
                                      ├── aws_db_subnet_group.subnet_group
                                      ├── aws_db_parameter_group.parameter_group
                                      ├── aws_security_group.postgresql
                                      ├── aws_vpc_security_group_ingress_rule.*
                                      ├── aws_vpc_security_group_egress_rule.postgresql_all
                                      └── aws_db_instance.postgresql
```

**Rule:** The component module contains zero `data` source blocks. All resolved values flow from the composite via explicit input variables.

## Quick Start

```hcl
module "postgresql" {
  source = "./modules/postgresql/composite"

  app_name       = "sqd"
  component_name = "db"
  environment    = "nonprod"
  identifier     = "feat-123"

  vpc_name        = "platform-nonprod-vpc"
  subnet_filter_tags = { Tier = "data" }
  kms_key_alias   = "alias/platform-rds-nonprod"
  log_bucket_name = "platform-rds-logs-nonprod"

  engine_version    = "15.4"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  db_name           = "appdb"
  username          = "dbadmin"

  ingress_security_group_ids = ["sg-0123456789abcdef0"]

  tags = { Team = "platform" }
}
```

## Environment Defaults

| Setting | nonprod | prod |
|---------|---------|------|
| `multi_az` | `false` | `true` |
| `deletion_protection` | `false` | `true` |
| `skip_final_snapshot` | `true` | `false` |
| `backup_retention_period` | `1` | `7` |
| `monitoring_interval` | `0` | `60` |
| `performance_insights_enabled` | `false` | `true` |

All defaults are overridable via explicit input variables.

## Security Controls (Always Enforced)

- `storage_encrypted = true` with a caller-provided KMS key
- `rds.force_ssl = 1` via parameter group (cannot be overridden by callers)
- No hardcoded CIDR blocks or security group IDs in any module

## Inputs

See [`modules/postgresql/composite/variables.tf`](modules/postgresql/composite/variables.tf) for the full variable reference with descriptions.

### Key Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `app_name` | Application alias (e.g. sqd) | `string` | yes |
| `component_name` | Component alias (e.g. db) | `string` | yes |
| `environment` | `nonprod` or `prod` | `string` | yes |
| `identifier` | Build identifier (e.g. feat-123) | `string` | yes |
| `vpc_name` | VPC Name tag | `string` | yes |
| `kms_key_alias` | KMS key alias | `string` | yes |
| `log_bucket_name` | S3 log bucket name | `string` | yes |
| `engine_version` | PostgreSQL version (e.g. 15.4) | `string` | yes |
| `instance_class` | RDS instance class | `string` | yes |
| `allocated_storage` | Storage in GiB | `number` | yes |
| `subnet_filter_tags` | Tags to filter subnets | `map(string)` | no |
| `ingress_cidr_blocks` | Allowed ingress CIDRs | `list(string)` | no |
| `ingress_security_group_ids` | Allowed ingress SG IDs | `list(string)` | no |
| `parameters` | Custom PostgreSQL parameters | `map(string)` | no |
| `monitoring_role_name` | IAM role name for monitoring | `string` | no |
| `tags` | Additional resource tags | `map(string)` | no |

## Outputs

| Name | Description |
|------|-------------|
| `db_instance_id` | RDS instance identifier |
| `db_instance_arn` | RDS instance ARN |
| `db_instance_endpoint` | Connection endpoint (host:port) |
| `db_instance_port` | Database port (5432) |
| `db_subnet_group_id` | DB subnet group identifier |
| `security_group_id` | Security group ID |
| `parameter_group_id` | Parameter group identifier |

## Examples

| Example | Description |
|---------|-------------|
| [nonprod-minimal](examples/nonprod-minimal/) | Minimum viable Non-Production setup |
| [prod-hardened](examples/prod-hardened/) | Full Production security configuration |
| [multi-az](examples/multi-az/) | Multi-AZ override on a nonprod instance |
| [read-replica](examples/read-replica/) | Read replica from an existing primary |
| [custom-parameters](examples/custom-parameters/) | Custom PostgreSQL parameter tuning |

## Running Tests

```bash
# Run all unit tests (no AWS credentials required)
terraform test

# Run a specific test file
terraform test -filter=tests/security.tftest.hcl
```

## Validation

```bash
# Format
terraform fmt -recursive

# Validate component
cd modules/postgresql/component && terraform init && terraform validate

# Validate composite
cd modules/postgresql/composite && terraform init && terraform validate

# Static analysis
checkov -d modules/postgresql/component
checkov -d modules/postgresql/composite
```

## Naming Convention

Resources follow the platform taxonomy: `<appname>-<component>-<environment>-<identifier>`

| Segment | Example |
|---------|---------|
| `appname` | `sqd`, `guac` |
| `component` | `db`, `asg` |
| `environment` | `dev`, `uat`, `prd` |
| `identifier` | `feat-123`, `bld-99` |

DB identifiers exceeding 63 characters are truncated; the `Name` tag always retains the full untruncated value.
