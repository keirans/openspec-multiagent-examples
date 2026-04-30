locals {
  base_name = "${var.appname}-${var.component_name}-${var.environment}-${var.identifier}"

  # Ensure name doesn't exceed 63 characters for RDS
  resource_name = substr(local.base_name, 0, length(local.base_name) > 63 ? 63 : length(local.base_name))

  multi_az            = var.environment == "prd" ? true : false
  skip_final_snapshot = var.environment == "prd" ? false : true

  common_tags = merge(
    {
      Name        = local.resource_name
      Environment = var.environment
      Component   = var.component_name
      App         = var.appname
    },
    var.tags
  )
}

resource "aws_db_subnet_group" "postgresql" {
  name       = local.resource_name
  subnet_ids = var.subnet_ids

  tags = local.common_tags
}

resource "aws_security_group" "postgresql" {
  name        = local.resource_name
  description = "Security group for PostgreSQL RDS ${local.resource_name}"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # In a real scenario, this would be restricted
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = local.common_tags
}

resource "aws_db_instance" "postgresql" {
  identifier = local.resource_name

  engine                = "postgres"
  engine_version        = var.engine_version
  instance_class        = var.instance_class
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"

  db_name  = var.db_name
  username = var.master_username
  password = var.master_password

  db_subnet_group_name   = aws_db_subnet_group.postgresql.name
  vpc_security_group_ids = [aws_security_group.postgresql.id]

  # Security & Compliance
  storage_encrypted = true
  kms_key_id        = var.kms_key_id

  # Availability & Backup
  multi_az                = local.multi_az
  backup_retention_period = var.backup_retention_period
  skip_final_snapshot     = local.skip_final_snapshot
  copy_tags_to_snapshot   = true

  # Maintenance
  auto_minor_version_upgrade = true
  maintenance_window         = "Mon:00:00-Mon:03:00"
  backup_window              = "03:00-06:00"

  tags = local.common_tags
}
