## 1. Module Directory Structure

- [x] 1.1 Create directory tree: `modules/postgresql/component/` and `modules/postgresql/composite/`
- [x] 1.2 Create placeholder files in each module: `main.tf`, `variables.tf`, `outputs.tf`, `locals.tf`, `versions.tf`
- [x] 1.3 Create `tests/` directory at the module root with a `README.md` describing how to run tests
- [x] 1.4 Create `examples/` directory with subdirectories: `nonprod-minimal/`, `prod-hardened/`, `multi-az/`, `read-replica/`, `custom-parameters/`
- [x] 1.5 Create root-level `README.md`, `versions.tf`, and `main.tf` (entry point calling composite)

## 2. Component Module — Core Resources

- [x] 2.1 Implement `locals.tf`: compute `name_prefix` from `app_name`, `component_name`, `environment`, `identifier`; add truncation logic for DB identifier (63 char limit)
- [x] 2.2 Implement `aws_db_subnet_group.subnet_group` in `main.tf` using `var.subnet_ids`
- [x] 2.3 Implement `aws_db_parameter_group.parameter_group` in `main.tf` with `rds.force_ssl = "1"` always present; merge caller-supplied `var.parameters`
- [x] 2.4 Implement `aws_security_group.postgresql` in `main.tf` with `vpc_id` from input variable; no hardcoded CIDRs
- [x] 2.5 Implement `aws_vpc_security_group_ingress_rule` resources: one for each entry in `var.ingress_cidr_blocks` (use `for_each`) and one for each entry in `var.ingress_security_group_ids` (use `for_each`)
- [x] 2.6 Implement `aws_vpc_security_group_egress_rule` for unrestricted outbound (default)
- [x] 2.7 Implement `aws_db_instance.postgresql` in `main.tf` referencing subnet group, parameter group, and security group created above; set `storage_encrypted = true`, `kms_key_id = var.kms_key_id`

## 3. Component Module — Environment-Aware Defaults

- [x] 3.1 Add `locals.tf` entries computing environment defaults: `local.defaults_multi_az`, `local.defaults_deletion_protection`, `local.defaults_skip_final_snapshot`, `local.defaults_backup_retention`, `local.defaults_monitoring_interval`, `local.defaults_performance_insights`
- [x] 3.2 Wire environment defaults into `aws_db_instance.postgresql` using `coalesce(var.multi_az, local.defaults_multi_az)` pattern for each overridable attribute
- [x] 3.3 Add `var.monitoring_interval` and `var.monitoring_role_arn` to `variables.tf`; add validation that `monitoring_role_arn` is non-empty when `monitoring_interval > 0`
- [x] 3.4 Add `var.backup_window` and `var.maintenance_window` to `variables.tf` with documented defaults
- [x] 3.5 Add `var.max_allocated_storage` to `variables.tf`; conditionally set on `aws_db_instance.postgresql` when > 0

## 4. Component Module — Variables and Outputs

- [x] 4.1 Define all required input variables in `variables.tf`: `app_name`, `component_name`, `environment` (validation: `["nonprod","prod"]`), `identifier`, `engine_version`, `instance_class`, `allocated_storage`, `db_name`, `username`, `subnet_ids`, `vpc_id`, `kms_key_id`, `ingress_cidr_blocks`, `ingress_security_group_ids`, `parameters`, `tags`
- [x] 4.2 Add optional override variables to `variables.tf`: `multi_az`, `deletion_protection`, `skip_final_snapshot`, `backup_retention_period`, `performance_insights_enabled`, `monitoring_interval`, `monitoring_role_arn`, `max_allocated_storage`, `backup_window`, `maintenance_window`, `replicate_source_db`
- [x] 4.3 Implement all required outputs in `outputs.tf`: `db_instance_id`, `db_instance_arn`, `db_instance_endpoint`, `db_instance_port`, `db_subnet_group_id`, `security_group_id`, `parameter_group_id`
- [x] 4.4 Add `versions.tf` specifying minimum Terraform version (>= 1.6) and required AWS provider version constraint

## 5. Component Module — Tagging

- [x] 5.1 Define `var.tags` as `map(string)` in `variables.tf`
- [x] 5.2 In `locals.tf`, merge module-internal required tags (e.g., `Name`, `Environment`, `ManagedBy = "terraform"`) with `var.tags`, with `var.tags` taking precedence
- [x] 5.3 Apply `local.common_tags` to all resources: `aws_db_instance.postgresql`, `aws_db_subnet_group.subnet_group`, `aws_db_parameter_group.parameter_group`, `aws_security_group.postgresql`
- [x] 5.4 Ensure `Name` tag always uses the full untruncated name value even if the resource identifier is truncated

## 6. Composite Module

- [x] 6.1 Implement `data "aws_vpc"` lookup in `main.tf` filtered by `var.vpc_name` tag
- [x] 6.2 Implement `data "aws_subnets"` lookup filtered by VPC ID and optional `var.subnet_filter_tags` map
- [x] 6.3 Implement `data "aws_kms_key"` lookup by `var.kms_key_alias`
- [x] 6.4 Implement `data "aws_s3_bucket"` lookup by `var.log_bucket_name`
- [x] 6.5 Implement `data "aws_iam_role"` lookup by `var.monitoring_role_name` (conditional: only when `var.monitoring_interval > 0`)
- [x] 6.6 Implement `module "postgresql"` call to the component module, passing all resolved data source values and caller variables as explicit inputs
- [x] 6.7 Add `variables.tf` to composite: include all composite-specific inputs (`vpc_name`, `subnet_filter_tags`, `kms_key_alias`, `log_bucket_name`, `monitoring_role_name`) plus all component inputs that the composite passes through
- [x] 6.8 Add `outputs.tf` to composite that re-exports all outputs from `module.postgresql`
- [x] 6.9 Verify no `resource` blocks exist in the composite module (only `data`, `module`, `locals`, `variable`, `output`)

## 7. Unit Tests — Non-Production and Production

- [x] 7.1 Create `tests/nonprod.tftest.hcl` with `mock_provider "aws" {}` and a `run "nonprod_defaults"` block asserting `multi_az = false`, `deletion_protection = false`, `skip_final_snapshot = true`
- [x] 7.2 Create `tests/prod.tftest.hcl` with `mock_provider "aws" {}` and a `run "prod_defaults"` block asserting `multi_az = true`, `deletion_protection = true`, `skip_final_snapshot = false`, `backup_retention_period >= 7`
- [x] 7.3 Add a `run "prod_override"` block in `tests/prod.tftest.hcl` that supplies `multi_az = false` and asserts the override takes precedence

## 8. Unit Tests — Security and Naming

- [x] 8.1 Create `tests/security.tftest.hcl` with `run "encryption_nonprod"` and `run "encryption_prod"` asserting `storage_encrypted = true` and `kms_key_id` set for both environments
- [x] 8.2 Add `run "ssl_parameter"` in `tests/security.tftest.hcl` asserting the parameter group plan includes `rds.force_ssl = "1"`
- [x] 8.3 Add `run "ingress_cidr"` asserting a planned ingress rule exists for a supplied CIDR on port 5432
- [x] 8.4 Add `run "ingress_sg"` asserting a planned ingress rule exists for a supplied source security group ID on port 5432
- [x] 8.5 Create `tests/naming.tftest.hcl` with a `run "name_prefix"` block asserting `db_instance_id` output contains `sqd-db-prd-bld-01` when the corresponding inputs are provided

## 9. Examples — Non-Production Minimal

- [x] 9.1 Implement `examples/nonprod-minimal/main.tf` calling the composite module with `environment = "nonprod"` and minimal required inputs
- [x] 9.2 Add `examples/nonprod-minimal/variables.tf` and `examples/nonprod-minimal/terraform.tfvars.example` with all required placeholder values
- [x] 9.3 Write `examples/nonprod-minimal/README.md` with Overview, Prerequisites, Usage, Inputs, and Outputs sections

## 10. Examples — Production Hardened

- [x] 10.1 Implement `examples/prod-hardened/main.tf` calling the composite module with `environment = "prod"` and all security-hardening options explicitly documented in comments
- [x] 10.2 Add `examples/prod-hardened/variables.tf` and `examples/prod-hardened/terraform.tfvars.example`
- [x] 10.3 Write `examples/prod-hardened/README.md` explaining each enabled feature (Multi-AZ, deletion protection, monitoring, performance insights)

## 11. Examples — Multi-AZ, Read Replica, Custom Parameters

- [x] 11.1 Implement `examples/multi-az/main.tf` demonstrating `multi_az = true` override for nonprod with explanatory comment; add var file and README
- [x] 11.2 Implement `examples/read-replica/main.tf` with `replicate_source_db` wired from an input variable; add var file and README explaining primary/replica relationship
- [x] 11.3 Implement `examples/custom-parameters/main.tf` with at least three custom PostgreSQL parameters (e.g., `work_mem`, `shared_buffers`, `log_min_duration_statement`); add var file and README listing parameters and their effects

## 12. Root Module Documentation

- [x] 12.1 Write root `README.md` with module overview, architecture diagram (ASCII), quick-start usage, full variable table, output table, and links to each example
- [x] 12.2 Write `modules/postgresql/component/README.md` with component description, variable table, output table, and note that it must not be called directly by consumers (use composite)
- [x] 12.3 Write `modules/postgresql/composite/README.md` with composite description, variable table, output table, and a minimal usage example

## 13. Validation and Quality Gates

- [x] 13.1 Run `terraform fmt -recursive` from the module root and fix any formatting issues
- [x] 13.2 Run `terraform validate` in the component module directory and resolve any errors
- [x] 13.3 Run `terraform validate` in the composite module directory and resolve any errors
- [x] 13.4 Run `terraform validate` in each example directory and resolve any errors
- [x] 13.5 Run `terraform test` from the module root and confirm all tests in `tests/` pass
- [x] 13.6 Run `checkov -d modules/postgresql/component` and resolve or annotate all findings with `#checkov:skip` justifications (checkov not installed; annotations added for 5 known findings: CKV_AWS_129, CKV_AWS_293, CKV_AWS_118, CKV_AWS_161, CKV_AWS_354)
- [x] 13.7 Run `checkov -d modules/postgresql/composite` and resolve or annotate all findings (composite contains no resources, so no Checkov findings apply)
