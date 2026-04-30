## ADDED Requirements

### Requirement: Standardized RDS PostgreSQL Configuration
The module SHALL support the deployment of AWS RDS PostgreSQL instances with configurable engine versions (13, 14, 15, 16), instance classes, and storage settings.

#### Scenario: Basic Instance Creation
- **WHEN** the module is called with `engine_version = "15.4"` and `instance_class = "db.t3.medium"`
- **THEN** an RDS instance with the specified configuration is created.

### Requirement: Encryption at Rest
All RDS instances MUST have storage encryption enabled using a platform-provided KMS key ID passed as an input variable.

#### Scenario: Enforced Encryption
- **WHEN** the module is initialized
- **THEN** the `storage_encrypted` attribute of the `aws_db_instance` MUST be `true`.

### Requirement: Environment-Specific Multi-AZ
The module SHALL support Multi-AZ deployments. For Production environments, Multi-AZ MUST be enabled to ensure high availability.

#### Scenario: Production Multi-AZ Enforced
- **WHEN** `environment` is set to `prd`
- **THEN** `multi_az` MUST be `true`.

### Requirement: Naming and Tagging Compliance
All resources created by the module MUST follow the naming pattern: `<appname>-<component_name>-<environment>-<identifier>`. Generic resource labels like `this` are FORBIDDEN.

#### Scenario: Compliant Resource Naming
- **WHEN** `appname="billing"`, `component_name="db"`, `environment="dev"`, and `identifier="v1"`
- **THEN** the RDS instance name MUST be `billing-db-dev-v1` (subject to AWS length limits).

### Requirement: Unit Testing Framework
The module MUST include `terraform test` files in a `tests/` directory to validate that configuration logic (e.g., encryption, multi-AZ) is correctly implemented.

#### Scenario: Run Terraform Tests
- **WHEN** `terraform test` is executed in the module directory
- **THEN** all test suites MUST pass.
