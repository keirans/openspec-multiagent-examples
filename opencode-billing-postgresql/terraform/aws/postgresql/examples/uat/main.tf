terraform {
  required_version = ">= 1.0"
}

provider "aws" {
  region = "us-east-1"
}

module "postgresql" {
  source = "../../composite"

  appname         = "billing"
  component_name  = "db"
  environment    = "uat"
  identifier     = "bld-001"

  vpc_id         = "vpc-0123456789abcdef0"

  database_name      = "billing_uat"

  allocated_storage      = 50
  max_allocated_storage = 100

  engine_version = "15.4"

  multi_az = false

  encrypt_at_rest    = false
  encrypt_in_transit = false
  iam_authentication = false

  enable_query_log      = true
  enable_performance_insights = true
  performance_insights_retention = 7

  backup_retention_days = 3
  backup_window       = "02:00-03:00"
  maintenance_window = "sun:03:00-sun:04:00"

  deletion_protection = true
  skip_final_snapshot = false

  db_parameter_group_family = "postgres15"

  master_username = "postgres"
  master_password = "uat-password-change-me"

  tags = {
    Project     = "billing"
    CostCenter = "billing"
  }
}