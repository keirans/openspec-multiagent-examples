## ADDED Requirements

### Requirement: Minimal Non-Production Example
The `examples/nonprod-minimal/` directory SHALL contain a self-contained root module demonstrating the minimum viable configuration for a Non-Production PostgreSQL database using the composite module. It SHALL include a `README.md` explaining inputs and usage.

#### Scenario: Non-prod example initialises and validates
- **WHEN** `terraform init && terraform validate` is run from `examples/nonprod-minimal/`
- **THEN** both commands succeed with no errors

#### Scenario: Non-prod example uses composite module
- **WHEN** the example source is inspected
- **THEN** it calls the composite module (not the component directly) and sets `environment = "nonprod"`

### Requirement: Production-Hardened Example
The `examples/prod-hardened/` directory SHALL contain an example demonstrating a production configuration with all security features enabled: Multi-AZ, deletion protection, enhanced monitoring, performance insights, encrypted storage, and SSL enforcement. It SHALL include a `README.md` explaining each enabled feature and its purpose.

#### Scenario: Production example initialises and validates
- **WHEN** `terraform init && terraform validate` is run from `examples/prod-hardened/`
- **THEN** both commands succeed with no errors

#### Scenario: Production example sets all hardened options
- **WHEN** the example source is inspected
- **THEN** it sets `environment = "prod"` and explicitly documents Multi-AZ, deletion protection, monitoring interval, and performance insights

### Requirement: Multi-AZ Example
The `examples/multi-az/` directory SHALL contain an example showing how to enable Multi-AZ for a Non-Production workload (overriding the nonprod default) and the production Multi-AZ configuration side-by-side using variable files. It SHALL include a `README.md` describing when and why to use Multi-AZ outside of production.

#### Scenario: Multi-AZ example initialises and validates
- **WHEN** `terraform init && terraform validate` is run from `examples/multi-az/`
- **THEN** both commands succeed with no errors

#### Scenario: Multi-AZ explicitly enabled in nonprod
- **WHEN** the example source is inspected
- **THEN** `multi_az = true` is explicitly set with a comment explaining the nonprod override rationale

### Requirement: Read Replica Example
The `examples/read-replica/` directory SHALL demonstrate how to provision an RDS read replica using the component module. The primary instance ARN SHALL be supplied as an input variable. The example SHALL include a `README.md` describing the primary/replica relationship and required IAM permissions.

#### Scenario: Read replica example initialises and validates
- **WHEN** `terraform init && terraform validate` is run from `examples/read-replica/`
- **THEN** both commands succeed with no errors

#### Scenario: Replica uses replicate_source_db parameter
- **WHEN** the example source is inspected
- **THEN** the component module call includes a `replicate_source_db` variable set to the primary instance ARN input

### Requirement: Custom Parameter Group Example
The `examples/custom-parameters/` directory SHALL demonstrate how to supply a custom parameter map to tune PostgreSQL settings (e.g., `work_mem`, `shared_buffers`, `log_min_duration_statement`). It SHALL include a `README.md` listing the parameters used and their expected effect.

#### Scenario: Custom parameter example initialises and validates
- **WHEN** `terraform init && terraform validate` is run from `examples/custom-parameters/`
- **THEN** both commands succeed with no errors

#### Scenario: Custom parameters appear in parameter map
- **WHEN** the example source is inspected
- **THEN** at least three custom PostgreSQL parameters are supplied in the `parameters` variable map

### Requirement: Example README Standards
Every example directory SHALL contain a `README.md` with the following sections: **Overview** (what the example demonstrates), **Prerequisites** (required platform resources), **Usage** (how to run the example), **Inputs** (variable table), and **Outputs** (output table).

#### Scenario: README present in every example
- **WHEN** the `examples/` directory is listed
- **THEN** each subdirectory contains a `README.md` file

#### Scenario: README contains required sections
- **WHEN** a README is inspected
- **THEN** it contains Overview, Prerequisites, Usage, Inputs, and Outputs sections

### Requirement: Example Variable Files
Each example SHALL provide a `terraform.tfvars.example` file with placeholder values for all required variables, allowing a user to copy it to `terraform.tfvars` and fill in their environment-specific values.

#### Scenario: Example var file present
- **WHEN** an example directory is inspected
- **THEN** a `terraform.tfvars.example` file is present with all required variable placeholders populated
