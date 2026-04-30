mock_provider "aws" {}

variables {
  app_name          = "sqd"
  component_name    = "db"
  identifier        = "sec-01"
  engine_version    = "15.4"
  instance_class    = "db.t3.micro"
  allocated_storage = 20
  db_name           = "appdb"
  username          = "dbadmin"
  subnet_ids        = ["subnet-00000001", "subnet-00000002"]
  vpc_id            = "vpc-00000001"
  kms_key_id        = "arn:aws:kms:us-east-1:123456789012:key/mock-kms-key"
}

run "encryption_nonprod" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  variables {
    environment = "nonprod"
  }

  assert {
    condition     = aws_db_instance.postgresql.storage_encrypted == true
    error_message = "Expected storage_encrypted to be true in nonprod"
  }

  assert {
    condition     = aws_db_instance.postgresql.kms_key_id == "arn:aws:kms:us-east-1:123456789012:key/mock-kms-key"
    error_message = "Expected kms_key_id to match the supplied value in nonprod"
  }
}

run "encryption_prod" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  variables {
    environment = "prod"
  }

  assert {
    condition     = aws_db_instance.postgresql.storage_encrypted == true
    error_message = "Expected storage_encrypted to be true in prod"
  }

  assert {
    condition     = aws_db_instance.postgresql.kms_key_id == "arn:aws:kms:us-east-1:123456789012:key/mock-kms-key"
    error_message = "Expected kms_key_id to match the supplied value in prod"
  }
}

run "ssl_parameter" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  variables {
    environment = "nonprod"
  }

  assert {
    condition     = anytrue([for p in aws_db_parameter_group.parameter_group.parameter : p.name == "rds.force_ssl" && p.value == "1"])
    error_message = "Expected rds.force_ssl = 1 to be present in the parameter group"
  }
}

run "ingress_cidr" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  variables {
    environment         = "nonprod"
    ingress_cidr_blocks = ["10.0.0.0/8"]
  }

  assert {
    condition     = contains(keys(aws_vpc_security_group_ingress_rule.postgresql_cidr), "10.0.0.0/8")
    error_message = "Expected an ingress rule for CIDR 10.0.0.0/8"
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.postgresql_cidr["10.0.0.0/8"].from_port == 5432
    error_message = "Expected ingress rule for CIDR to target port 5432"
  }
}

run "ingress_sg" {
  command = plan

  module {
    source = "./modules/postgresql/component"
  }

  variables {
    environment                = "nonprod"
    ingress_security_group_ids = ["sg-0123456789abcdef0"]
  }

  assert {
    condition     = contains(keys(aws_vpc_security_group_ingress_rule.postgresql_sg), "sg-0123456789abcdef0")
    error_message = "Expected an ingress rule for source security group sg-0123456789abcdef0"
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.postgresql_sg["sg-0123456789abcdef0"].from_port == 5432
    error_message = "Expected ingress rule for SG to target port 5432"
  }
}
