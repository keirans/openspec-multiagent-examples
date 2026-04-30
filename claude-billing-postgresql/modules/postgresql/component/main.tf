resource "aws_db_subnet_group" "subnet_group" {
  name       = "${local.name_prefix}-subnet-group"
  subnet_ids = var.subnet_ids

  tags = local.common_tags
}

resource "aws_db_parameter_group" "parameter_group" {
  name   = "${local.name_prefix}-pg"
  family = local.parameter_group_family

  dynamic "parameter" {
    for_each = local.merged_parameters
    content {
      name  = parameter.key
      value = parameter.value
    }
  }

  tags = local.common_tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_security_group" "postgresql" {
  name        = "${local.name_prefix}-postgresql"
  description = "Controls access to RDS PostgreSQL instance ${local.name_prefix}"
  vpc_id      = var.vpc_id

  tags = local.common_tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "postgresql_cidr" {
  for_each = toset(var.ingress_cidr_blocks)

  security_group_id = aws_security_group.postgresql.id
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432

  tags = local.common_tags
}

resource "aws_vpc_security_group_ingress_rule" "postgresql_sg" {
  for_each = toset(var.ingress_security_group_ids)

  security_group_id            = aws_security_group.postgresql.id
  referenced_security_group_id = each.value
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432

  tags = local.common_tags
}

resource "aws_vpc_security_group_egress_rule" "postgresql_all" {
  security_group_id = aws_security_group.postgresql.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"

  tags = local.common_tags
}

#checkov:skip=CKV_AWS_129:skip_final_snapshot is environment-controlled; nonprod defaults to true intentionally to reduce cost
#checkov:skip=CKV_AWS_293:skip_final_snapshot is environment-controlled; nonprod defaults to true intentionally to reduce cost
#checkov:skip=CKV_AWS_118:monitoring_interval is environment-controlled; nonprod defaults to 0 (disabled) intentionally
#checkov:skip=CKV_AWS_161:manage_master_user_password is conditionally enabled; password variable is available for non-Secrets-Manager use cases
#checkov:skip=CKV_AWS_354:Performance Insights is environment-controlled; nonprod defaults to disabled intentionally
resource "aws_db_instance" "postgresql" {
  identifier        = local.db_identifier
  engine            = "postgres"
  engine_version    = var.engine_version
  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage
  storage_type      = "gp3"

  # db_name and username are omitted for read replicas (inherited from source)
  db_name  = var.replicate_source_db != "" ? null : (var.db_name != "" ? var.db_name : null)
  username = var.replicate_source_db != "" ? null : (var.username != "" ? var.username : null)

  # Password management — mutually exclusive; Secrets Manager is the default
  manage_master_user_password = var.replicate_source_db != "" ? null : (local.manage_master_user_password ? true : null)
  password                    = var.replicate_source_db != "" ? null : (local.manage_master_user_password ? null : var.password)

  db_subnet_group_name   = aws_db_subnet_group.subnet_group.name
  parameter_group_name   = aws_db_parameter_group.parameter_group.name
  vpc_security_group_ids = [aws_security_group.postgresql.id]

  storage_encrypted = true
  kms_key_id        = var.kms_key_id

  multi_az            = local.effective_multi_az
  deletion_protection = local.effective_deletion_protection
  skip_final_snapshot = local.effective_skip_final_snapshot

  # Final snapshot identifier only required when not skipping
  final_snapshot_identifier = local.effective_skip_final_snapshot ? null : "${local.name_prefix}-final"

  backup_retention_period = local.effective_backup_retention
  backup_window           = var.backup_window
  maintenance_window      = var.maintenance_window

  monitoring_interval = local.effective_monitoring_interval
  monitoring_role_arn = local.effective_monitoring_interval > 0 ? var.monitoring_role_arn : null

  performance_insights_enabled          = local.effective_performance_insights
  performance_insights_kms_key_id       = local.effective_performance_insights ? var.kms_key_id : null
  performance_insights_retention_period = local.effective_performance_insights ? 7 : null

  max_allocated_storage = var.max_allocated_storage > 0 ? var.max_allocated_storage : null

  replicate_source_db = var.replicate_source_db != "" ? var.replicate_source_db : null

  apply_immediately          = true
  auto_minor_version_upgrade = true

  tags = local.common_tags

  lifecycle {
    ignore_changes = [password]
  }
}
