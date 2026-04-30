## Context

The platform requires a standardized way to deploy AWS RDS PostgreSQL instances. To maintain architectural consistency, we follow a **Composite/Component** pattern. This separates the low-level resource configuration (Component) from the higher-level environment orchestration and data lookups (Composite).

## Goals / Non-Goals

**Goals:**
- Implement a reusable **Component Module** for AWS RDS PostgreSQL.
- Implement a **Composite Module** that handles data lookups (VPC, Subnets, KMS) and passes them to the Component.
- Enforce platform-mandated security (encryption at rest, TLS in transit).
- Standardize naming conventions using the `<app>-<component>-<env>-<id>` pattern.
- Integrate `terraform test` for unit testing module logic.

**Non-Goals:**
- Management of VPC or Subnet creation (these are platform-provided).
- Management of application-level database schemas or users.

## Decisions

- **Decision: Composite/Component Pattern**
  - **Rationale**: Ensures that individual components are modular and testable without side-effects from data source lookups.
  - **Alternatives**: Single-tier monolithic modules (rejected due to coupling).

- **Decision: Terraform Test Framework**
  - **Rationale**: Native support in Terraform 1.6+ provides a consistent experience for infrastructure engineers without needing Go/Terratest expertise.
  - **Alternatives**: Terratest (rejected for higher complexity), Checkov-only (rejected for lack of functional logic testing).

- **Decision: Explicit Platform Inputs**
  - **Rationale**: The Component module MUST NOT perform data source lookups for shared platform resources (VPC, KMS, Subnets). These values are passed from the Composite module.
  - **Alternatives**: Inline data lookups (rejected per platform architectural standards).

- **Decision: Resource Naming and Labeling**
  - **Rationale**: Descriptive resource labels (e.g., `resource "aws_db_instance" "postgresql"`) improve readability over generic labels (e.g., `this`).
  - **Alternatives**: Using `this` (rejected per platform standards).

## Risks / Trade-offs

- **[Risk] Cost of Multi-AZ** → **Mitigation**: Multi-AZ is conditionally enabled based on the `environment` variable, defaulting to `true` only for `prd`.
- **[Risk] Terraform Version Compatibility** → **Mitigation**: The module will specify a `required_version >= 1.6.0` constraint to support `terraform test`.
- **[Risk] RDS Snapshot Management** → **Mitigation**: `skip_final_snapshot` will be `true` for Non-Prod and `false` for Prod to prevent data loss in higher environments.
