# Root module — thin entry point delegating to the composite module.
# Consumers who want to call this module directly should use the composite module instead.
# See examples/ for common usage patterns.

module "postgresql" {
  source = "./modules/postgresql/composite"

  app_name       = var.app_name
  component_name = var.component_name
  environment    = var.environment
  identifier     = var.identifier

  vpc_name             = var.vpc_name
  subnet_filter_tags   = var.subnet_filter_tags
  kms_key_alias        = var.kms_key_alias
  log_bucket_name      = var.log_bucket_name
  monitoring_role_name = var.monitoring_role_name

  engine_version    = var.engine_version
  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage

  db_name  = var.db_name
  username = var.username
  password = var.password

  ingress_cidr_blocks        = var.ingress_cidr_blocks
  ingress_security_group_ids = var.ingress_security_group_ids

  parameters = var.parameters

  multi_az                     = var.multi_az
  deletion_protection          = var.deletion_protection
  skip_final_snapshot          = var.skip_final_snapshot
  backup_retention_period      = var.backup_retention_period
  performance_insights_enabled = var.performance_insights_enabled
  monitoring_interval          = var.monitoring_interval
  max_allocated_storage        = var.max_allocated_storage
  backup_window                = var.backup_window
  maintenance_window           = var.maintenance_window
  replicate_source_db          = var.replicate_source_db

  tags = var.tags
}
