## ADDED Requirements

### Requirement: VPC and Subnet Data Lookup
The composite module SHALL resolve the VPC ID and subnet IDs using `data` source lookups. Lookups SHALL be driven by input variables (e.g., VPC name tag or VPC ID). The resolved subnet IDs SHALL be passed to the component module via explicit input variables.

#### Scenario: Subnets resolved by VPC name tag
- **WHEN** `vpc_name` is provided
- **THEN** the composite looks up the VPC by the `Name` tag and retrieves all subnets tagged for database use, passing their IDs to the component module

#### Scenario: Subnets filtered by tag
- **WHEN** `subnet_filter_tags` is provided (e.g., `{ "Tier" = "data" }`)
- **THEN** only subnets matching all provided tags are included in the subnet list passed to the component

### Requirement: KMS Key Data Lookup
The composite module SHALL resolve the KMS key ARN by alias using a `data "aws_kms_key"` lookup driven by a `kms_key_alias` input variable. The resolved ARN SHALL be passed to the component module as `kms_key_id`.

#### Scenario: KMS key resolved by alias
- **WHEN** `kms_key_alias = "alias/platform-rds"` is provided
- **THEN** the composite resolves the KMS key ARN and passes it to the component module's `kms_key_id` variable

### Requirement: S3 Log Bucket Data Lookup
The composite module SHALL resolve the S3 logging bucket name using a `data "aws_s3_bucket"` lookup driven by a `log_bucket_name` input variable. The resolved bucket name SHALL be passed to the component module for RDS log export configuration.

#### Scenario: S3 bucket resolved and passed to component
- **WHEN** `log_bucket_name` is provided
- **THEN** the composite resolves the bucket and passes the name to the component for log export configuration

### Requirement: No Resource Provisioning in Composite
The composite module SHALL NOT directly create any AWS resources. All resource creation SHALL be delegated to the component module. The composite is responsible only for data lookups and variable passing.

#### Scenario: Composite contains no resource blocks
- **WHEN** the composite module source is inspected
- **THEN** no `resource` blocks are present; only `data`, `module`, `variable`, `output`, and `locals` blocks are used

### Requirement: Component Module Delegation
The composite module SHALL call the component module as a child module, passing all resolved and caller-supplied values as explicit input variables. The composite SHALL NOT pass any `data` source references directly to resource arguments — all data source values MUST be extracted into local values or passed via the module call.

#### Scenario: All component inputs supplied via module call
- **WHEN** the composite module is planned
- **THEN** the child module call block contains explicit assignments for all required component variables, sourced from data lookups or composite input variables

### Requirement: Composite Outputs
The composite module SHALL re-export all outputs from the component module, making them available to the caller without modification.

#### Scenario: Composite outputs mirror component outputs
- **WHEN** the composite module is planned
- **THEN** all outputs defined in the component module are accessible as outputs of the composite module

### Requirement: Environment Variable Propagation
The composite module SHALL accept an `environment` variable and pass it through to the component module unchanged.

#### Scenario: Environment value propagated
- **WHEN** `environment = "prod"` is set on the composite
- **THEN** the component module call receives `environment = "prod"`

### Requirement: IAM Monitoring Role Lookup
When enhanced monitoring is enabled (`monitoring_interval > 0`), the composite module SHALL resolve the monitoring IAM role ARN using a `data "aws_iam_role"` lookup driven by a `monitoring_role_name` input variable, and pass the resolved ARN to the component module.

#### Scenario: Monitoring role resolved and passed
- **WHEN** `monitoring_interval = 60` and `monitoring_role_name` is provided
- **THEN** the composite resolves the IAM role ARN and passes it to the component as `monitoring_role_arn`
