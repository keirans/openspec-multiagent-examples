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
  environment    = "prd"
  identifier     = "bld-001"

  vpc_id         = "vpc-0123456789abcdef0"

  database_name      = "billing_prd"

  instance_class = "db.r6g.large"

  allocated_storage      = 100
  max_allocated_storage = 500

  engine_version = "15.4"

  multi_az = true

  encrypt_at_rest    = true
  kms_key_id         = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
  encrypt_in_transit = true
  iam_authentication = true

  enable_query_log      = true
  enable_performance_insights = true
  performance_insights_retention = 31

  backup_retention_days = 7
  backup_window       = "01:00-02:00"
  maintenance_window = "sun:02:00-sun:03:00"

  deletion_protection = true
  skip_final_snapshot = false

  db_parameter_group_family = "postgres15"

  master_username = "postgres"
  master_password = "prd-password-change-me"

  tags = {
    Project     = "billing"
    CostCenter = "billing"
  }
}