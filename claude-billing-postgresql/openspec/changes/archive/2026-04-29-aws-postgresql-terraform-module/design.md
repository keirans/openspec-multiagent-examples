## Context

The platform uses a Composite/Component Terraform pattern across all modules. There is currently no shared PostgreSQL module — each workload provisions its own RDS resources ad-hoc, producing drift in naming, security controls, and monitoring configuration between teams. This design establishes the canonical implementation that all PostgreSQL workloads will reference.

Platform-provided dependencies (VPC, subnets, KMS keys, S3 log buckets) are resolved at the composite layer via data sources; the component layer receives only concrete values. All new modules must comply with platform naming taxonomy, pass `terraform test`, and clear Checkov static analysis.

## Goals / Non-Goals

**Goals:**
- Deliver a component module (`modules/postgresql/component`) containing all RDS PostgreSQL resources with no data source lookups.
- Deliver a composite module (`modules/postgresql/composite`) that resolves platform resources and calls the component.
- Provide a `terraform test` suite with unit tests for Non-Production and Production configurations.
- Provide runnable examples covering five common use cases, each self-contained with a README.
- Enforce platform naming taxonomy, resource label standards, and security controls throughout.

**Non-Goals:**
- Aurora PostgreSQL — this module targets RDS PostgreSQL only. Aurora is a separate module.
- Multi-region replication — cross-region replicas are out of scope.
- Database schema management — DDL migrations are the application's responsibility.
- Provisioning VPC, subnets, KMS keys, or S3 log buckets — these are always platform-provided.
- Helm/ArgoCD integration — that wiring is done in the platform layer, not here.

## Decisions

### 1. Composite/Component Split

**Decision:** Separate the module into `composite` (data lookups + orchestration) and `component` (resource provisioning only).

**Rationale:** Mandated by the platform architectural pattern. The component module can be unit-tested with mock inputs without needing real AWS resources. The composite can be swapped or extended without modifying the tested component. Mixing data sources into a component makes it impossible to test in isolation.

**Alternative considered:** Single flat module. Rejected — violates platform pattern and prevents isolated unit testing.

### 2. Native `terraform test` over Terratest

**Decision:** Use `.tftest.hcl` files with the native `terraform test` framework (Terraform ≥ 1.6).

**Rationale:** No additional toolchain (Go, Terratest) required. Tests are written in HCL, consistent with the rest of the module. Native mocking support (`mock_provider`) allows unit tests to validate plan outputs without deploying infrastructure, keeping CI fast and cost-free.

**Alternative considered:** Terratest (Go). Rejected — adds a Go toolchain dependency and requires real infrastructure for most assertions. Reserved for integration/end-to-end test phases outside this scope.

### 3. Environment-Aware Defaults via `environment` Variable

**Decision:** Accept a single `environment` variable (`nonprod` | `prod`) with sensible defaults, and allow per-feature overrides via explicit variables.

**Rationale:** Operators should not need to know which specific flags to set for a safe production deployment. The `environment` variable provides safe defaults (`multi_az = true`, `deletion_protection = true`, `skip_final_snapshot = false`, `backup_retention_period = 7`, `performance_insights_enabled = true` for prod) while explicit override variables give escape hatches where needed.

**Alternative considered:** Require operators to set every flag explicitly. Rejected — too error-prone; a forgotten `deletion_protection = true` in prod is a critical incident waiting to happen.

### 4. Resource Labels: Descriptive, Not Generic

**Decision:** All `resource "<type>" "<label>"` blocks use descriptive labels matching the resource's function (e.g., `postgresql`, `subnet_group`, `parameter_group`, `ingress_sg`, `egress_sg`).

**Rationale:** Platform standard. The label `this` is prohibited. Descriptive labels make `terraform state` output, plan diffs, and error messages self-documenting.

### 5. Naming Convention Implementation

**Decision:** Resource names follow `<appname>-<component>-<environment>-<identifier>` using a `local.name_prefix` computed from input variables. Truncation applied per AWS service character limits using `substr`.

**Rationale:** Consistent naming enables discovery, cost allocation, and automated cleanup. Truncation logic centralised in one local prevents duplication across resource blocks.

### 6. Security Group Strategy

**Decision:** The component module creates one security group for the RDS instance. Ingress rules accept a list of allowed CIDR blocks and/or security group IDs as input variables. No hardcoded CIDRs.

**Rationale:** The component cannot look up application security groups (no data sources). The composite resolves them and passes IDs. Accepting both CIDRs and SG IDs covers container workloads (EKS pods) and EC2/Lambda callers.

## Risks / Trade-offs

| Risk | Mitigation |
|------|-----------|
| Terraform test `mock_provider` only validates plan-time logic, not apply-time AWS API behaviour | Document clearly that `terraform test` is unit-only; integration tests are separate pipeline stage |
| Component module inputs become a large variable surface area | Group related inputs with object-typed variables where semantically cohesive (e.g., `storage` object) |
| Checkov may flag legitimate configurations (e.g., non-prod `skip_final_snapshot = true`) | Use inline `#checkov:skip` annotations with justification comments for known acceptable deviations |
| AWS service limits on name length vary (e.g., DB identifier 63 chars, parameter group 255 chars) | Centralise truncation in `locals.tf` and test each resource name in unit tests |
| Read replica example requires the primary instance ARN as input | Example documents this clearly; the composite handles the lookup pattern |

## Open Questions

- **Checkov baseline version**: Should the CI pipeline pin a specific Checkov version, or float to latest? Floating risks breaking CI on new rules — recommend pinning and updating quarterly.
- **Engine version lifecycle**: When AWS deprecates a PostgreSQL engine version, the module default needs updating. Should this trigger a minor or major version bump of the module itself?
