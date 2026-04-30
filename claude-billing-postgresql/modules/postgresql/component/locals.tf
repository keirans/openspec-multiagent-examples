locals {
  # Naming — follows platform taxonomy: <appname>-<component>-<environment>-<identifier>
  name_prefix   = "${var.app_name}-${var.component_name}-${var.environment}-${var.identifier}"
  db_identifier = substr(local.name_prefix, 0, min(length(local.name_prefix), 63))

  # Derive PostgreSQL parameter group family from major engine version (e.g. "15.4" → "postgres15")
  engine_major_version   = split(".", var.engine_version)[0]
  parameter_group_family = "postgres${local.engine_major_version}"

  # Environment-aware defaults — all overridable via explicit input variables
  env_defaults = {
    nonprod = {
      multi_az                     = false
      deletion_protection          = false
      skip_final_snapshot          = true
      backup_retention_period      = 1
      monitoring_interval          = 0
      performance_insights_enabled = false
    }
    prod = {
      multi_az                     = true
      deletion_protection          = true
      skip_final_snapshot          = false
      backup_retention_period      = 7
      monitoring_interval          = 60
      performance_insights_enabled = true
    }
  }

  defaults = local.env_defaults[var.environment]

  # Effective values: explicit variable overrides take precedence over environment defaults
  effective_multi_az             = var.multi_az != null ? var.multi_az : local.defaults.multi_az
  effective_deletion_protection  = var.deletion_protection != null ? var.deletion_protection : local.defaults.deletion_protection
  effective_skip_final_snapshot  = var.skip_final_snapshot != null ? var.skip_final_snapshot : local.defaults.skip_final_snapshot
  effective_backup_retention     = var.backup_retention_period != null ? var.backup_retention_period : local.defaults.backup_retention_period
  effective_monitoring_interval  = var.monitoring_interval != null ? var.monitoring_interval : local.defaults.monitoring_interval
  effective_performance_insights = var.performance_insights_enabled != null ? var.performance_insights_enabled : local.defaults.performance_insights_enabled

  # Parameters — force_ssl applied last so it cannot be overridden by callers
  merged_parameters = merge(var.parameters, { "rds.force_ssl" = "1" })

  # Password strategy — use AWS Secrets Manager unless an explicit password is supplied
  manage_master_user_password = var.password == null

  # Tagging — module-managed tags merged with caller-supplied; caller takes precedence
  # Name tag always uses the full untruncated name_prefix even when db_identifier is truncated
  module_tags = {
    Name        = local.name_prefix
    Environment = var.environment
    ManagedBy   = "terraform"
  }
  common_tags = merge(local.module_tags, var.tags)
}
