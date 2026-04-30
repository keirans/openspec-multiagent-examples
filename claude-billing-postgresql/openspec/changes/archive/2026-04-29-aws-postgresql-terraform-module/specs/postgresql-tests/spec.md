## ADDED Requirements

### Requirement: Non-Production Unit Test
The test suite SHALL include a `.tftest.hcl` file that validates the component module's plan output for a Non-Production configuration using `mock_provider "aws"`. The test SHALL assert that nonprod environment defaults (no Multi-AZ, no deletion protection, skip final snapshot) are applied correctly.

#### Scenario: Non-prod defaults validated via mock plan
- **WHEN** the test runs with `environment = "nonprod"` and required inputs
- **THEN** the plan succeeds, `multi_az` is `false`, `deletion_protection` is `false`, and `skip_final_snapshot` is `true` in the planned resource attributes

### Requirement: Production Unit Test
The test suite SHALL include a `.tftest.hcl` file that validates the component module's plan output for a Production configuration using `mock_provider "aws"`. The test SHALL assert that prod defaults (Multi-AZ enabled, deletion protection enabled, no skip final snapshot, backup retention >= 7) are applied correctly.

#### Scenario: Production defaults validated via mock plan
- **WHEN** the test runs with `environment = "prod"` and required inputs
- **THEN** the plan succeeds, `multi_az` is `true`, `deletion_protection` is `true`, `skip_final_snapshot` is `false`, and `backup_retention_period >= 7`

### Requirement: Naming Convention Unit Test
The test suite SHALL include a test run that validates the resource naming convention. It SHALL assert that resource names follow the `<appname>-<component>-<environment>-<identifier>` pattern using the planned values of the `db_instance_id` and related outputs.

#### Scenario: Name format verified for DB identifier
- **WHEN** the test provides `app_name = "sqd"`, `component_name = "db"`, `environment = "prd"`, `identifier = "bld-01"`
- **THEN** the planned `db_instance_id` output contains the string `sqd-db-prd-bld-01`

### Requirement: Encryption Enforcement Test
The test suite SHALL include a test run that verifies encryption at rest is always enabled, regardless of environment, when a `kms_key_id` is supplied.

#### Scenario: Encryption at rest enforced in nonprod
- **WHEN** the test runs with `environment = "nonprod"` and a mock KMS key ARN
- **THEN** the planned resource has `storage_encrypted = true` and `kms_key_id` set to the supplied ARN

#### Scenario: Encryption at rest enforced in prod
- **WHEN** the test runs with `environment = "prod"` and a mock KMS key ARN
- **THEN** the planned resource has `storage_encrypted = true` and `kms_key_id` set to the supplied ARN

### Requirement: Security Group Ingress Test
The test suite SHALL include a test run that verifies ingress rules are correctly planned for both CIDR-based and security-group-based sources.

#### Scenario: CIDR-based ingress rule planned
- **WHEN** `ingress_cidr_blocks = ["10.0.0.0/8"]` is supplied
- **THEN** the plan includes an ingress rule for CIDR `10.0.0.0/8` on port 5432

#### Scenario: Security group ingress rule planned
- **WHEN** `ingress_security_group_ids = ["sg-0123456789abcdef0"]` is supplied
- **THEN** the plan includes an ingress rule referencing the source SG on port 5432

### Requirement: SSL Enforcement Test
The test suite SHALL include a test run that validates the parameter group plan includes `rds.force_ssl = "1"`.

#### Scenario: SSL parameter present in parameter group
- **WHEN** the module is planned with default settings
- **THEN** the planned parameter group resource contains a `parameter` block with `name = "rds.force_ssl"` and `value = "1"`

### Requirement: Production Override Test
The test suite SHALL include a test run that verifies explicit variable overrides take precedence over environment-based defaults.

#### Scenario: Multi-AZ disabled explicitly in prod
- **WHEN** `environment = "prod"` and `multi_az = false` is explicitly supplied
- **THEN** the planned resource has `multi_az = false`

### Requirement: Test Isolation via Mock Provider
All unit tests SHALL use `mock_provider "aws"` so they complete without AWS credentials or real infrastructure. Tests SHALL NOT require Terraform apply to validate plan-level assertions.

#### Scenario: Tests pass in CI without AWS credentials
- **WHEN** `terraform test` is run in an environment with no AWS credentials configured
- **THEN** all tests in the suite pass using mocked provider responses

### Requirement: Test File Organisation
Test files SHALL be located in the `tests/` directory at the module root. Each test file SHALL cover one logical scenario group (e.g., `nonprod.tftest.hcl`, `prod.tftest.hcl`, `naming.tftest.hcl`, `security.tftest.hcl`). A `README.md` in `tests/` SHALL describe how to run the tests.

#### Scenario: Tests discoverable by terraform test
- **WHEN** `terraform test` is run from the module root
- **THEN** all `.tftest.hcl` files in `tests/` are discovered and executed automatically
