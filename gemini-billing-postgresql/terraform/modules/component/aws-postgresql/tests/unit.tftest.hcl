mock_provider "aws" {}

variables {
  appname         = "testapp"
  component_name  = "db"
  environment     = "dev"
  identifier      = "v1"
  instance_class  = "db.t3.medium"
  master_password = "password123"
  vpc_id          = "vpc-12345"
  subnet_ids      = ["subnet-1", "subnet-2"]
  kms_key_id      = "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
}

run "validate_encryption_enforced" {
  command = plan

  assert {
    condition     = aws_db_instance.postgresql.storage_encrypted == true
    error_message = "Storage encryption must be enabled"
  }

  assert {
    condition     = aws_db_instance.postgresql.kms_key_id == "arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012"
    error_message = "KMS key ID must be set correctly"
  }
  }

run "validate_non_prod_logic" {
  command = plan

  variables {
    environment = "dev"
  }

  assert {
    condition     = aws_db_instance.postgresql.multi_az == false
    error_message = "Multi-AZ should be disabled in Non-Prod (dev)"
  }

  assert {
    condition     = aws_db_instance.postgresql.skip_final_snapshot == true
    error_message = "Skip final snapshot should be enabled in Non-Prod (dev)"
  }
}

run "validate_prod_logic" {
  command = plan

  variables {
    environment = "prd"
  }

  assert {
    condition     = aws_db_instance.postgresql.multi_az == true
    error_message = "Multi-AZ must be enabled in Prod (prd)"
  }

  assert {
    condition     = aws_db_instance.postgresql.skip_final_snapshot == false
    error_message = "Skip final snapshot must be disabled in Prod (prd)"
  }
}

run "validate_naming_taxonomy" {
  command = plan

  assert {
    condition     = aws_db_instance.postgresql.identifier == "testapp-db-dev-v1"
    error_message = "Resource naming taxonomy not followed"
  }
}
