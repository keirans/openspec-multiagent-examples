mock_provider "aws" {}

run "name_prefix" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  variables {
    app_name          = "sqd"
    component_name    = "db"
    environment       = "prod"
    identifier        = "bld-01"
    engine_version    = "15.4"
    instance_class    = "db.r6g.large"
    allocated_storage = 100
    db_name           = "appdb"
    username          = "dbadmin"
    subnet_ids        = ["subnet-00000001", "subnet-00000002"]
    vpc_id            = "vpc-00000001"
    kms_key_id        = "arn:aws:kms:us-east-1:123456789012:key/test-key-id"
  }

  assert {
    condition     = aws_db_instance.postgresql.identifier == "sqd-db-prod-bld-01"
    error_message = "Expected db identifier to be sqd-db-prod-bld-01, got: ${aws_db_instance.postgresql.identifier}"
  }

  assert {
    condition     = aws_security_group.postgresql.name == "sqd-db-prod-bld-01-postgresql"
    error_message = "Expected security group name to follow naming convention"
  }

  assert {
    condition     = aws_db_parameter_group.parameter_group.name == "sqd-db-prod-bld-01-pg"
    error_message = "Expected parameter group name to follow naming convention"
  }

  assert {
    condition     = aws_db_subnet_group.subnet_group.name == "sqd-db-prod-bld-01-subnet-group"
    error_message = "Expected subnet group name to follow naming convention"
  }
}
