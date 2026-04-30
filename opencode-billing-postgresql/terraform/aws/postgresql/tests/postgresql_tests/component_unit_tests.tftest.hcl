terraform {
  required_version = ">= 1.0"
}

include {
  path = find_in_parent_tfiles()
}

mock_provider "aws" {}

run "test_component_dev_defaults" {
  command = plan

  variables {
    appname        = "testapp"
    component_name = "db"
    environment   = "dev"
    vpc_id        = "vpc-test"
    subnet_ids    = ["subnet-1", "subnet-2"]
  }

  assert {
    condition     = aws_db_instance.postgresql.identifier == "testapp_db_dev"
    error_message = "Instance identifier should follow naming convention"
  }
}

run "test_component_security_group" {
  command = plan

  variables {
    appname        = "testapp"
    component_name = "db"
    environment   = "dev"
    vpc_id        = "vpc-test"
    subnet_ids    = ["subnet-1", "subnet-2"]
  }

  assert {
    condition     = aws_security_group.postgresql.name == "testapp_db_dev"
    error_message = "Security group should follow naming convention"
  }
}

run "test_component_subnet_group" {
  command = plan

  variables {
    appname        = "testapp"
    component_name = "db"
    environment   = "dev"
    vpc_id        = "vpc-test"
    subnet_ids    = ["subnet-1", "subnet-2"]
  }

  assert {
    condition     = aws_db_subnet_group.postgresql.name == "testapp_db_dev"
    error_message = "Subnet group should follow naming convention"
  }
}