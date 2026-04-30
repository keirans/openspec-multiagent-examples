locals {
  instance_class_map = {
    dev = "db.t3.micro"
    uat = "db.t3.small"
    tst = "db.t3.small"
    prd = "db.r6g.large"
  }

  resolved_instance_class = var.instance_class != null ? var.instance_class : local.instance_class_map[var.environment]
  resolved_database_name = var.database_name != null ? var.database_name : var.appname
  identifier_suffix  = var.identifier != "" ? "-${var.identifier}" : ""
}

resource "aws_db_instance" "postgresql" {
  identifier = "${var.appname}_${var.component_name}_${var.environment}${local.identifier_suffix}"

  engine            = "postgres"
  engine_version   = var.engine_version

  db_name  = lower(local.resolved_database_name)
  username = var.master_username
  password = var.master_password

  instance_class     = local.resolved_instance_class
  allocated_storage = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type    = "gp2"

  storage_encrypted = var.encrypt_at_rest
  kms_key_id       = var.encrypt_at_rest && var.kms_key_id != null ? var.kms_key_id : null

  db_subnet_group_name = aws_rds_subnet_group.postgresql[0].name
  vpc_security_group_ids = concat([aws_security_group.postgresql.id], var.db_security_groups)

  parameter_group_name = aws_db_parameter_group.postgresql[0].name

  multi_az = var.environment == "prd" ? true : var.multi_az

  backup_retention_period = var.backup_retention_days
  backup_window       = var.backup_window
  maintenance_window = var.maintenance_window

  port = 5432

  publicly_accessible = false

  deletion_protection  = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  enabled_cloudwatch_logs_exports = concat(
    ["postgresql", "error"],
    var.enable_query_log ? ["general", "slowquery"] : []
  )

  performance_insights_enabled  = var.enable_performance_insights
  performance_insights_retention = var.enable_performance_insights ? var.performance_insights_retention : null

  iam_database_authentication_enabled = var.iam_authentication

  tags = merge(
    {
      Name        = "${var.appname}-${var.component_name}-${var.environment}${local.identifier_suffix}"
      Environment = var.environment
      Component  = var.component_name
    },
    var.tags
  )

  lifecycle {
    create_before_destroy = true
  }
}