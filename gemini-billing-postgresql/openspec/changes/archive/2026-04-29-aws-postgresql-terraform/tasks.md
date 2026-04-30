## 1. Project Scaffolding

- [x] 1.1 Create `aws-postgresql` component module directory structure.
- [x] 1.2 Create `aws-postgresql` composite module directory structure.
- [x] 1.3 Create `examples/` directory with `dev` and `prd` subdirectories.

## 2. Component Module Implementation

- [x] 2.1 Define input variables for RDS PostgreSQL (engine, instance_class, storage, etc.).
- [x] 2.2 Implement `aws_db_subnet_group` using the mandated naming taxonomy.
- [x] 2.3 Implement `aws_security_group` for the database instance.
- [x] 2.4 Implement the `aws_db_instance` resource with enforced encryption and environment-conditional Multi-AZ.
- [x] 2.5 Define module outputs for connection strings, identifiers, and security group IDs.

## 3. Composite Module Implementation

- [x] 3.1 Define orchestration variables (appname, component_name, environment, identifier).
- [x] 3.2 Implement data source lookups for platform-provided VPC, subnets, and KMS keys.
- [x] 3.3 Instantiate the `aws-postgresql` component module and pass variables from lookups.

## 4. Testing and Validation

- [x] 4.1 Create `tests/unit.tftest.hcl` to validate encryption and Multi-AZ logic.
- [x] 4.2 Run `terraform fmt` and `terraform validate` across all modules.
- [x] 4.3 Execute `terraform test` and verify all test suites pass.
- [x] 4.4 Perform static analysis using Checkov and resolve any findings.

## 5. Documentation

- [x] 5.1 Write comprehensive `README.md` documentation for the component module.
- [x] 5.2 Write comprehensive `README.md` documentation for the composite module.
- [x] 5.3 Provide functional usage examples in the `examples/` directory for Dev and Prod tiers.
