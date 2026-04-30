mock_provider "aws" {}

variables {
  app_name            = "sqd"
  component_name      = "db"
  environment         = "prod"
  identifier          = "bld-01"
  engine_version      = "15.4"
  instance_class      = "db.r6g.large"
  allocated_storage   = 100
  db_name             = "appdb"
  username            = "dbadmin"
  subnet_ids          = ["subnet-00000001", "subnet-00000002"]
  vpc_id              = "vpc-00000001"
  kms_key_id          = "arn:aws:kms:us-east-1:123456789012:key/test-key-id"
  monitoring_role_arn = "arn:aws:iam::123456789012:role/rds-monitoring"
}

run "prod_defaults" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  assert {
    condition     = aws_db_instance.postgresql.multi_az == true
    error_message = "Expected multi_az to be true for prod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.deletion_protection == true
    error_message = "Expected deletion_protection to be true for prod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.skip_final_snapshot == false
    error_message = "Expected skip_final_snapshot to be false for prod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.backup_retention_period >= 7
    error_message = "Expected backup_retention_period to be at least 7 for prod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.performance_insights_enabled == true
    error_message = "Expected performance_insights_enabled to be true for prod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.monitoring_interval == 60
    error_message = "Expected monitoring_interval to be 60 for prod environment"
  }
}

run "prod_override" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  variables {
    multi_az = false
  }

  assert {
    condition     = aws_db_instance.postgresql.multi_az == false
    error_message = "Expected explicit multi_az = false to override prod default of true"
  }

  assert {
    condition     = aws_db_instance.postgresql.deletion_protection == true
    error_message = "Expected deletion_protection to remain true (only multi_az was overridden)"
  }
}
