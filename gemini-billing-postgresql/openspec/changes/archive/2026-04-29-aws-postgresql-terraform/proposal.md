## Why

The platform currently lacks a standardized, reusable, and unit-tested Terraform module for AWS PostgreSQL RDS instances. By providing a module that supports both Non-Production and Production workloads with built-in validation, we ensure consistency, security, and reliability across all billing environments.

## What Changes

- **New Component Module**: Create a standalone Terraform module for AWS RDS PostgreSQL following the component pattern.
- **New Composite Module**: Create a composite module to demonstrate parent-level orchestration and data lookups.
- **Unit Testing**: Implement `terraform test` suites to verify configuration logic (e.g., encryption, multi-AZ settings).
- **Documentation & Examples**: Add comprehensive READMEs and example directories for typical Non-Prod and Prod use cases.
- **Standardized Naming**: Enforce the platform's naming taxonomy and resource labeling rules across all RDS-related resources.

## Capabilities

### New Capabilities
- `aws-postgresql`: Provides a reusable contract for deploying AWS PostgreSQL RDS instances, including support for custom parameter groups, subnet groups, and security group rules.

### Modified Capabilities
<!-- No existing capabilities are being modified by this infrastructure addition. -->

## Impact

- **Infrastructure Repositories**: Introduction of a new core component.
- **CI/CD Pipelines**: New testing requirements using `terraform test` and Checkov.
- **Security Compliance**: Enhanced enforcement of encryption-at-rest and transit through standardized configurations.
