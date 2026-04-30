## ADDED Requirements

### Requirement: AWS PostgreSQL Module - Non-Production Support
The Terraform module SHALL support provisioning AWS RDS PostgreSQL instances for Non-Production environments (dev, uat, tst) with cost-optimized configurations.

#### Scenario: Provision dev environment PostgreSQL
- **WHEN** module is invoked with `environment = "dev"`
- **THEN** the module provisions a single-AZ PostgreSQL instance with db.t3.micro instance class

#### Scenario: Provision uat environment PostgreSQL
- **WHEN** module is invoked with `environment = "uat"`
- **THEN** the module provisions a single-AZ PostgreSQL instance with db.t3.small instance class

### Requirement: AWS PostgreSQL Module - Production Support
The Terraform module SHALL support provisioning AWS RDS PostgreSQL instances for Production environments (prd) with high availability and enterprise security.

#### Scenario: Provision prod environment PostgreSQL
- **WHEN** module is invoked with `environment = "prd"`
- **THEN** the module provisions a Multi-AZ PostgreSQL instance with db.r6g.large instance class

#### Scenario: Production high availability
- **WHEN** module is invoked with `environment = "prd"` and `multi_az = true`
- **THEN** the module provisions PRIMARY and STANDBY instances in different availability zones

### Requirement: AWS PostgreSQL Module - Security Configuration
The Terraform module SHALL support configurable security settings including encryption at rest, encryption in transit, and IAM authentication.

#### Scenario: Enable encryption at rest
- **WHEN** `encrypt_at_rest = true` is set
- **THEN** the PostgreSQL instance storage SHALL be encrypted using the provided KMS key

#### Scenario: Enable encryption in transit
- **WHEN** `encrypt_in_transit = true` is set
- **THEN** the PostgreSQL instance SHALL require SSL/TLS connections

#### Scenario: Enable IAM authentication
- **WHEN** `iam_authentication = true` is set
- **THEN** the PostgreSQL instance SHALL support IAM-based authentication

### Requirement: AWS PostgreSQL Module - Observability
The Terraform module SHALL support configurable logging and monitoring options.

#### Scenario: Enable query logging
- **WHEN** `enable_query_log = true` is set
- **THEN** the PostgreSQL instance SHALL enable query logging

#### Scenario: Enable performance insights
- **WHEN** `enable_performance_insights = true` is set
- **THEN** the PostgreSQL instance SHALL enable Performance Insights with the provided retention period

### Requirement: AWS PostgreSQL Module - Naming Convention
The Terraform module SHALL follow the platform naming taxonomy for all resources.

#### Scenario: Resource naming
- **WHEN** module is invoked with `appname = "billing"`, `component_name = "db"`, `environment = "prd"`
- **THEN** all resources SHALL be named following the pattern `billing_db_prd_<identifier>`

### Requirement: AWS PostgreSQL Module - Testing
The Terraform module SHALL include unit tests using the Terraform testing framework.

#### Scenario: Terraform validate passes
- **WHEN** `terraform validate` is run
- **THEN** the command SHALL exit with code 0

#### Scenario: Terraform test passes
- **WHEN** `terraform test` is run
- **THEN** all tests SHALL pass

### Requirement: AWS PostgreSQL Module - Documentation
The Terraform module SHALL include comprehensive documentation with examples.

#### Scenario: README documentation
- **WHEN** the module is reviewed
- **THEN** a comprehensive README.md SHALL exist at the module root with usage examples

#### Scenario: Environment examples
- **WHEN** a user consults the documentation
- **THEN** the README SHALL include examples for dev, uat, and prod environments