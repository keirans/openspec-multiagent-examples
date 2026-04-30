## Why

The platform currently lacks a reusable, environment-aware Terraform module for AWS RDS PostgreSQL, requiring teams to hand-craft database infrastructure per project — leading to inconsistent configurations, missing security controls, and no shared testing baseline. Establishing a validated, composite/component Terraform module now unblocks both Non-Production and Production workloads while enforcing platform standards from day one.

## What Changes

- Introduce a **PostgreSQL component module** (`modules/postgresql/component`) that provisions RDS PostgreSQL resources (instance, parameter group, subnet group, security group) accepting only explicit input variables — no data source lookups.
- Introduce a **PostgreSQL composite module** (`modules/postgresql/composite`) that performs all data lookups (VPC, subnets, KMS key, S3 logging bucket) and delegates to the component module.
- Add **Terraform unit tests** (`tests/`) covering Non-Production and Production configurations using the native `terraform test` framework.
- Add **example configurations** (`examples/`) demonstrating common use cases: minimal non-prod, production-hardened, multi-AZ, read replica, and custom parameter group setups.
- Provide **comprehensive documentation** (`README.md` at root and within each module) describing inputs, outputs, usage, and environment-specific behaviour.

## Capabilities

### New Capabilities

- `postgresql-component`: Core RDS PostgreSQL component module — provisions the DB instance, parameter group, subnet group, and security group from explicit inputs. No data lookups. Supports non-prod/prod feature flags for Multi-AZ, deletion protection, enhanced monitoring, performance insights, and encryption settings.
- `postgresql-composite`: Composite orchestrator module — resolves platform-provided resources (VPC, subnets, KMS key, S3 log bucket) via data sources and passes resolved values into the component module. Single entry point for consumers.
- `postgresql-tests`: Native `terraform test` suite — unit tests that validate Non-Production and Production variable combinations, naming convention compliance, security control enforcement, and output correctness without deploying real infrastructure.
- `postgresql-examples`: Curated example root modules demonstrating minimal non-prod, production-hardened, multi-AZ, read replica, and custom parameter group configurations, each with its own `README.md`.

### Modified Capabilities

## Impact

- **New modules**: `modules/postgresql/component/`, `modules/postgresql/composite/`
- **New tests**: `tests/` directory with `.tftest.hcl` files covering unit scenarios
- **New examples**: `examples/` directory with multiple subdirectories
- **Documentation**: Root `README.md` plus per-module and per-example `README.md` files
- **Dependencies**: Assumes platform-provided VPC, subnets, KMS key, and S3 logging bucket — no new AWS account-level dependencies introduced
- **CI/CD**: Tests must pass via `terraform test`; Checkov must report no failures on component and composite modules
