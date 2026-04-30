## ADDED Requirements

### Requirement: RDS Instance Provisioning
The component module SHALL provision an `aws_db_instance` resource for PostgreSQL with configurable engine version, instance class, allocated storage, and storage type. The resource label MUST be `postgresql`.

#### Scenario: Default provisioning with required inputs
- **WHEN** the module is called with `engine_version`, `instance_class`, `allocated_storage`, `db_name`, `username`, `subnet_ids`, and `kms_key_id`
- **THEN** an `aws_db_instance.postgresql` resource is planned with `engine = "postgres"` and the supplied values applied

#### Scenario: Storage autoscaling enabled
- **WHEN** `max_allocated_storage` is set to a value greater than `allocated_storage`
- **THEN** the instance plan includes `max_allocated_storage` equal to the supplied value, enabling RDS storage autoscaling

### Requirement: DB Subnet Group
The component module SHALL create an `aws_db_subnet_group` resource using the provided list of subnet IDs. The resource label MUST be `subnet_group`.

#### Scenario: Subnet group created from provided IDs
- **WHEN** `subnet_ids` contains two or more subnet IDs
- **THEN** an `aws_db_subnet_group.subnet_group` resource is planned with all provided IDs included

### Requirement: Custom Parameter Group
The component module SHALL create an `aws_db_parameter_group` resource. Callers MAY supply a map of custom parameters; the default SHALL be an empty map resulting in an empty parameter group using the platform default PostgreSQL family. The resource label MUST be `parameter_group`.

#### Scenario: Default parameter group with no custom parameters
- **WHEN** no custom parameters are supplied
- **THEN** an `aws_db_parameter_group.parameter_group` resource is planned with an empty `parameter` block

#### Scenario: Custom parameters applied
- **WHEN** `parameters` map is supplied with key-value pairs (e.g., `log_connections = "1"`)
- **THEN** the parameter group plan includes a `parameter` block for each supplied key-value pair

### Requirement: Security Group
The component module SHALL create an `aws_security_group` for the RDS instance, with separate `aws_vpc_security_group_ingress_rule` and `aws_vpc_security_group_egress_rule` resources. The security group resource label MUST be `postgresql`. Ingress rules SHALL accept a list of source CIDR blocks and/or source security group IDs as explicit input variables. No CIDRs or SG IDs SHALL be hardcoded.

#### Scenario: Ingress from CIDR blocks
- **WHEN** `ingress_cidr_blocks` contains one or more CIDR ranges
- **THEN** ingress rules are planned for each CIDR on the PostgreSQL port (5432)

#### Scenario: Ingress from security group IDs
- **WHEN** `ingress_security_group_ids` contains one or more SG IDs
- **THEN** ingress rules are planned for each source SG on port 5432

#### Scenario: Egress unrestricted by default
- **WHEN** no egress override is provided
- **THEN** an egress rule allowing all outbound traffic is planned

### Requirement: Encryption at Rest
The component module SHALL enforce encryption at rest using a caller-provided KMS key ID. `storage_encrypted` MUST be `true` and `kms_key_id` MUST be set to the supplied value. The module SHALL NOT default to AWS-managed keys.

#### Scenario: Encryption with caller KMS key
- **WHEN** `kms_key_id` is set to a valid KMS key ARN or ID
- **THEN** the instance plan has `storage_encrypted = true` and `kms_key_id` equal to the supplied value

### Requirement: Encryption in Transit
The component module SHALL enforce SSL/TLS connections by including `rds.force_ssl = 1` in the parameter group when `engine_family` is `postgres`.

#### Scenario: SSL enforced via parameter group
- **WHEN** the module is applied with default settings
- **THEN** the parameter group plan includes `rds.force_ssl` set to `"1"`

### Requirement: Environment-Aware Defaults
The component module SHALL accept an `environment` variable with value `nonprod` or `prod` and apply safe defaults for each tier. Production defaults SHALL enable `multi_az`, `deletion_protection`, and `performance_insights_enabled`, set `skip_final_snapshot = false`, and set `backup_retention_period` to at least 7 days. Non-production defaults SHALL set `multi_az = false`, `deletion_protection = false`, and `skip_final_snapshot = true`. All defaults MUST be overridable by explicit input variables.

#### Scenario: Production environment defaults applied
- **WHEN** `environment = "prod"` and no override variables are set
- **THEN** the instance plan has `multi_az = true`, `deletion_protection = true`, `skip_final_snapshot = false`, `backup_retention_period >= 7`, and `performance_insights_enabled = true`

#### Scenario: Non-production environment defaults applied
- **WHEN** `environment = "nonprod"` and no override variables are set
- **THEN** the instance plan has `multi_az = false`, `deletion_protection = false`, and `skip_final_snapshot = true`

#### Scenario: Explicit override takes precedence
- **WHEN** `environment = "prod"` and `multi_az = false` is explicitly set
- **THEN** the instance plan has `multi_az = false`, overriding the prod default

### Requirement: Naming Convention Compliance
All resources created by the component module SHALL follow the platform naming taxonomy `<appname>-<component>-<environment>-<identifier>`. Resource names SHALL be computed from input variables `app_name`, `component_name`, `environment`, and `identifier`. Names exceeding AWS service character limits SHALL be truncated using `substr` at the limit boundary. Tags SHALL always use the full untruncated name.

#### Scenario: Name prefix constructed correctly
- **WHEN** `app_name = "sqd"`, `component_name = "db"`, `environment = "prd"`, `identifier = "feat-123"` are provided
- **THEN** the computed name prefix is `sqd-db-prd-feat-123`

#### Scenario: Long names truncated for DB identifier
- **WHEN** the computed name exceeds 63 characters (RDS DB identifier limit)
- **THEN** the DB instance identifier is truncated to 63 characters and the `Name` tag retains the full untruncated value

### Requirement: No Data Source Lookups
The component module MUST NOT contain any `data` source blocks. All values required for resource creation SHALL be received as input variables.

#### Scenario: Module plan succeeds with no AWS credentials
- **WHEN** the module is planned using `mock_provider` in terraform test with no real AWS credentials
- **THEN** the plan succeeds because no data source lookups are attempted

### Requirement: Outputs
The component module SHALL expose the following outputs: `db_instance_id`, `db_instance_arn`, `db_instance_endpoint`, `db_instance_port`, `db_subnet_group_id`, `security_group_id`, `parameter_group_id`.

#### Scenario: All outputs present in plan
- **WHEN** the module is planned with valid inputs
- **THEN** all required output values are present and reference the corresponding resource attributes

### Requirement: Enhanced Monitoring
The component module SHALL support optional enhanced monitoring by accepting a `monitoring_interval` variable (valid values: 0, 1, 5, 10, 15, 30, 60 seconds). When `monitoring_interval > 0`, a `monitoring_role_arn` MUST also be supplied. The default SHALL be `0` for nonprod and `60` for prod.

#### Scenario: Enhanced monitoring disabled
- **WHEN** `monitoring_interval = 0`
- **THEN** the instance plan has `monitoring_interval = 0` and no monitoring role is referenced

#### Scenario: Enhanced monitoring enabled with role
- **WHEN** `monitoring_interval = 60` and `monitoring_role_arn` is provided
- **THEN** the instance plan has `monitoring_interval = 60` and `monitoring_role_arn` set to the supplied ARN

### Requirement: Automated Backups and Maintenance Windows
The component module SHALL accept `backup_window` and `maintenance_window` as input variables with documented defaults. Backup retention SHALL be configurable and default to `1` day for nonprod and `7` days for prod.

#### Scenario: Default backup and maintenance windows applied
- **WHEN** no window overrides are provided
- **THEN** the instance plan includes non-empty `backup_window` and `maintenance_window` values

### Requirement: Resource Tagging
The component module SHALL apply a `tags` map to all created resources. The caller SHALL supply the tags map. The module SHALL merge any module-internal required tags with the caller-supplied tags, with caller tags taking precedence.

#### Scenario: Caller tags applied to all resources
- **WHEN** `tags = { "CostCenter" = "engineering" }` is supplied
- **THEN** all planned resources include the `CostCenter` tag
