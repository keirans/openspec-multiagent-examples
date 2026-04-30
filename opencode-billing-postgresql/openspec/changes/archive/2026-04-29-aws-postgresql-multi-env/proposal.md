## Why

The billing platform requires PostgreSQL databases on AWS to support both Non-Production and Production workloads. Currently, there is no standardized, tested, and documented Terraform module for provisioning AWS RDS PostgreSQL instances. This change establishes a production-ready PostgreSQL module with comprehensive testing and documentation to ensure reliability and repeatability across environments.

## What Changes

- Create a new Terraform module for AWS RDS PostgreSQL with support for Non-Production and Production configurations
- Implement the Composite/Component pattern as per platform standards
- Add unit tests using Terraform testing framework (terratest)
- Document with examples for dev, uat, and prod environments

## Capabilities

### New Capabilities

- `aws-postgresql-module`: Terraform module for provisioning AWS RDS PostgreSQL instances supporting Non-Production and Production workloads with configurable settings for performance, security, and high availability

### Modified Capabilities

None — this is a new capability.

## Impact

- New module directory: `terraform/aws/postgresql/`
- Test files: `terraform/aws/postgresql/tests/`
- Documentation: `terraform/aws/postgresql/README.md` with examples