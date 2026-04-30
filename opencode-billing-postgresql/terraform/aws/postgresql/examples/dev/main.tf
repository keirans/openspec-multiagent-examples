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
  environment    = "dev"
  identifier     = "bld-001"

  vpc_id         = "vpc-0123456789abcdef0"

  database_name      = "billing_dev"

  allocated_storage      = 20
  max_allocated_storage = 50

  engine_version = "15.4"

  multi_az = false

  encrypt_at_rest    = false
  encrypt_in_transit = false
  iam_authentication = false

  enable_query_log      = false
  enable_performance_insights = false

  backup_retention_days = 1

  deletion_protection = false
  skip_final_snapshot = true

  db_parameter_group_family = "postgres15"

  master_username = "postgres"
  master_password = "dev-password-change-me"

  tags = {
    Project     = "billing"
    CostCenter = "billing"
  }
}