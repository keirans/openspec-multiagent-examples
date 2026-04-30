module "postgresql_dev" {
  source = "../../modules/composite/aws-postgresql"

  appname        = "billing"
  component_name = "db"
  environment    = "dev"
  identifier     = "v1"

  instance_class  = "db.t3.medium"
  master_password = "TemporaryPassword123!"

  vpc_name      = "dev-platform-vpc"
  kms_key_alias = "platform-rds-key"

  tags = {
    Owner = "BillingTeam"
  }
}

output "db_endpoint" {
  value = module.postgresql_dev.db_instance_endpoint
}
