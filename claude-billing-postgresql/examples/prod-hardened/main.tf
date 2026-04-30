module "postgresql" {
  source = "../../modules/postgresql/composite"

  # Naming
  app_name       = var.app_name
  component_name = "db"
  environment    = "prod"
  identifier     = var.identifier

  # Platform resource lookups
  vpc_name           = var.vpc_name
  subnet_filter_tags = { Tier = "data" }
  kms_key_alias      = var.kms_key_alias
  log_bucket_name    = var.log_bucket_name

  # Enhanced monitoring — IAM role resolved by composite via monitoring_role_name
  monitoring_role_name = var.monitoring_role_name

  # Engine — gp3 storage, production-sized instance
  engine_version    = "15.4"
  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage

  # Storage autoscaling — allows RDS to grow up to max_allocated_storage automatically
  max_allocated_storage = var.max_allocated_storage

  # Database
  db_name  = var.db_name
  username = var.username

  # Networking
  ingress_security_group_ids = var.app_security_group_ids

  # Production security hardening — these are prod defaults but listed explicitly for clarity
  multi_az                     = true  # Standby in a second AZ for high availability
  deletion_protection          = true  # Prevent accidental destruction
  skip_final_snapshot          = false # Always take a final snapshot on destroy
  backup_retention_period      = 7     # Retain 7 days of automated backups
  performance_insights_enabled = true  # Enable query-level performance analysis
  monitoring_interval          = 60    # Enhanced monitoring every 60 seconds

  tags = var.tags
}
