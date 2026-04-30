mock_provider "aws" {}

variables {
  app_name          = "sqd"
  component_name    = "db"
  environment       = "nonprod"
  identifier        = "test-01"
  engine_version    = "15.4"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  db_name           = "appdb"
  username          = "dbadmin"
  subnet_ids        = ["subnet-00000001", "subnet-00000002"]
  vpc_id            = "vpc-00000001"
  kms_key_id        = "arn:aws:kms:us-east-1:123456789012:key/test-key-id"
}

run "nonprod_defaults" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  assert {
    condition     = aws_db_instance.postgresql.multi_az == false
    error_message = "Expected multi_az to be false for nonprod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.deletion_protection == false
    error_message = "Expected deletion_protection to be false for nonprod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.skip_final_snapshot == true
    error_message = "Expected skip_final_snapshot to be true for nonprod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.backup_retention_period == 1
    error_message = "Expected backup_retention_period to be 1 for nonprod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.performance_insights_enabled == false
    error_message = "Expected performance_insights_enabled to be false for nonprod environment"
  }

  assert {
    condition     = aws_db_instance.postgresql.monitoring_interval == 0
    error_message = "Expected monitoring_interval to be 0 for nonprod environment"
  }
}
