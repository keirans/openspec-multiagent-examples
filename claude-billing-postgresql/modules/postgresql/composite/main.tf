# --- Platform Resource Data Lookups ---
# All data sources are resolved here. The component module receives only concrete values.

data "aws_vpc" "platform" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnets" "database" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.platform.id]
  }

  dynamic "filter" {
    for_each = var.subnet_filter_tags
    content {
      name   = "tag:${filter.key}"
      values = [filter.value]
    }
  }
}

data "aws_kms_key" "rds" {
  key_id = var.kms_key_alias
}

data "aws_s3_bucket" "logs" {
  bucket = var.log_bucket_name
}

data "aws_iam_role" "monitoring" {
  count = var.monitoring_role_name != "" ? 1 : 0
  name  = var.monitoring_role_name
}

# --- Component Module Delegation ---
# All resolved values and caller inputs are passed as explicit variables.
# No data source references are passed directly — all values flow through locals.

module "postgresql" {
  source = "../component"

  app_name       = var.app_name
  component_name = var.component_name
  environment    = var.environment
  identifier     = var.identifier

  engine_version    = var.engine_version
  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage

  db_name  = var.db_name
  username = var.username
  password = var.password

  subnet_ids                 = local.subnet_ids
  vpc_id                     = local.vpc_id
  ingress_cidr_blocks        = var.ingress_cidr_blocks
  ingress_security_group_ids = var.ingress_security_group_ids

  kms_key_id = local.kms_key_id

  parameters = var.parameters

  multi_az                     = var.multi_az
  deletion_protection          = var.deletion_protection
  skip_final_snapshot          = var.skip_final_snapshot
  backup_retention_period      = var.backup_retention_period
  performance_insights_enabled = var.performance_insights_enabled
  monitoring_interval          = var.monitoring_interval
  monitoring_role_arn          = local.monitoring_role_arn
  max_allocated_storage        = var.max_allocated_storage
  backup_window                = var.backup_window
  maintenance_window           = var.maintenance_window
  replicate_source_db          = var.replicate_source_db

  tags = var.tags
}
