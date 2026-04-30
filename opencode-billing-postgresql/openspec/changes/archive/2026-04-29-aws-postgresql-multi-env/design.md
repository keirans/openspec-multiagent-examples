## Context

The billing platform needs a standardized AWS RDS PostgreSQL module following the platform's Composite/Component Terraform pattern. This module must support both Non-Production (dev, uat) and Production (prd) environments with appropriate configurations for each tier. The module will be deployed via GitOps/ArgoCD.

## Goals / Non-Goals

**Goals:**
- Create a reusable Terraform module for AWS RDS PostgreSQL
- Support Non-Production environments: dev, uat with cost-optimized configurations
- Support Production environments: prd with high availability and enterprise security
- Implement unit testing using Terraform testing framework
- Document with examples for all environment types

**Non-Goals:**
- Multi-region deployment (single region only)
- Read replicas (handled at composite level)
- Database provisioning (DDL/schema management)

## Decisions

### Decision 1: Composite/Component Module Structure
**Chosen:** Use separate composite and component modules per platform pattern.

**Rationale:** Platform standards require data lookups in composite modules. Component modules receive all values as explicit inputs and must not contain data sources.

### Decision 2: Environment Differentiation
**Chosen:** Use `environment` variable to toggle between Non-Production and Production configurations.

**Rationale:** Single module with conditional logic is more maintainable than separate modules. Production requires multi-AZ, encryption at rest, and enhanced monitoring; Non-Production can use single-AZ and basic defaults.

**Alternatives Considered:**
- Separate modules for prod/non-prod → Rejected: Code duplication
- Terraform workspaces → Rejected: Not aligned with platform GitOps pattern

### Decision 3: Testing Framework
**Chosen:** Terraform test framework (native testing).

**Rationale:** Platform standard is terraform test. For more complex scenarios, terratest can be used as secondary.

### Decision 4: Database Name Strategy
**Chosen:** Use `database_name` variable with default `appname`.

**Rationale:** Allows flexibility for multiple databases while providing a sensible default following naming taxonomy.

### Decision 5: Security Configuration
**Chosen:** All security features configurable, not enabled by default.

**Rationale:** Non-Production may not need encryption at rest; Production should enable all security features. Make it opt-in per environment.

## Risks / Trade-offs

- [Risk: Parameter group management] → Mitigation: Accept custom parameters as input, allow platform-provided groups
- [Risk: Subnet routing dependencies] → Mitigation: Composite module passes subnet IDs as inputs; component does not lookup
- [Risk: Instance size differences] → Mitigation: Use map variable for environment-specific instance classes