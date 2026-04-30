terraform {
  required_version = ">= 1.0"
  mock_provider "aws" {}
}

mock_provider "aws" {}

run "test_dev_instance_class" {
  command = plan

  variables {
    appname        = "testapp"
    component_name = "db"
    environment   = "dev"
    identifier    = "test001"
    vpc_id        = "vpc-test"
    subnet_ids    = ["subnet-1", "subnet-2"]
  }

  assert {
    condition     = aws_db_instance.postgresql.instance_class == "db.t3.micro"
    error_message = "Dev environment should use db.t3.micro instance class"
  }
}

run "test_uat_instance_class" {
  command = plan

  variables {
    appname        = "testapp"
    component_name = "db"
    environment   = "uat"
    identifier    = "test001"
    vpc_id        = "vpc-test"
    subnet_ids    = ["subnet-1", "subnet-2"]
  }

  assert {
    condition     = aws_db_instance.postgresql.instance_class == "db.t3.small"
    error_message = "UAT environment should use db.t3.small instance class"
  }
}

run "test_prd_instance_class" {
  command = plan

  variables {
    appname        = "testapp"
    component_name = "db"
    environment   = "prd"
    identifier    = "test001"
    vpc_id        = "vpc-test"
    subnet_ids    = ["subnet-1", "subnet-2"]
  }

  assert {
    condition     = aws_db_instance.postgresql.instance_class == "db.r6g.large"
    error_message = "Production environment should use db.r6g.large instance class"
  }
}

run "test_prd_multi_az" {
  command = plan

  variables {
    appname        = "testapp"
    component_name = "db"
    environment   = "prd"
    identifier    = "test001"
    vpc_id        = "vpc-test"
    subnet_ids    = ["subnet-1", "subnet-2"]
  }

  assert {
    condition     = aws_db_instance.postgresql.multi_az == true
    error_message = "Production environment should enable Multi-AZ"
  }
}

run "test_encryption_at_rest" {
  command = plan

  variables {
    appname          = "testapp"
    component_name   = "db"
    environment     = "prd"
    identifier     = "test001"
    vpc_id         = "vpc-test"
    subnet_ids     = ["subnet-1", "subnet-2"]
    encrypt_at_rest = true
    kms_key_id     = "arn:aws:kms:us-east-1:123456789012:key/test-key"
  }

  assert {
    condition     = aws_db_instance.postgresql.storage_encrypted == true
    error_message = "Encryption at rest should be enabled"
  }
}

run "test_deletion_protection_prd" {
  command = plan

  variables {
    appname              = "testapp"
    component_name     = "db"
    environment        = "prd"
    identifier         = "test001"
    vpc_id             = "vpc-test"
    subnet_ids         = ["subnet-1", "subnet-2"]
    deletion_protection = true
  }

  assert {
    condition     = aws_db_instance.postgresql.deletion_protection == true
    error_message = "Production should have deletion protection enabled"
  }
}