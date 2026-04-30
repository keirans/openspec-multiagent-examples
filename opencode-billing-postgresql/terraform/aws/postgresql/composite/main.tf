data "aws_vpc" "selected" {
  id = var.vpc_id
}

data "aws_subnets" "database" {
  filter {
    name   = "vpc-id"
    values = [var.vpc_id]
  }
  filter {
    name   = "tag:Component"
    values = ["database"]
  }
}

data "aws_kms_key" "encryption" {
  key_id = var.encrypt_at_rest && var.kms_key_id != null ? var.kms_key_id : "alias/aws/rds"
}

resource "aws_kms_grant" "rds_encryption" {
  count = var.encrypt_at_rest && var.kms_key_id != null ? 1 : 0

  name             = "${var.appname}_${var.component_name}_${var.environment}_kms_grant"
  key_id           = var.kms_key_id
  grantee_principal = aws_db_instance.postgresql.arn
  operations       = ["Decrypt", "Encrypt", "GenerateDataKey", "ReEncryptFromKey", "ReEncryptToKey"]
  grant_creation_for_enable_role = true

  lifecycle {
    create_before_destroy = true
  }
}

module "postgresql" {
  source = "../component"

  appname       = var.appname
  component_name = var.component_name
  environment  = var.environment
  identifier   = var.identifier

  vpc_id       = var.vpc_id
  subnet_ids   = data.aws_subnets.database.ids

  database_name = var.database_name
  instance_class = var.instance_class

  allocated_storage      = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  engine_version      = var.engine_version

  multi_az = var.multi_az

  encrypt_at_rest = var.encrypt_at_rest
  kms_key_id     = var.encrypt_at_rest ? var.kms_key_id : null
  encrypt_in_transit = var.encrypt_in_transit
  iam_authentication = var.iam_authentication

  db_security_groups = var.db_security_groups

  enable_query_log  = var.enable_query_log
  enable_performance_insights = var.enable_performance_insights
  performance_insights_retention = var.performance_insights_retention

  backup_retention_days = var.backup_retention_days
  backup_window       = var.backup_window
  maintenance_window = var.maintenance_window

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  db_parameter_group_name = var.db_parameter_group_name
  db_parameter_group_family = var.db_parameter_group_family

  custom_parameters = var.custom_parameters

  master_username = var.master_username
  master_password = var.master_password

  tags = var.tags
}