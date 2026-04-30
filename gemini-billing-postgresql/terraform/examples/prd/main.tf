module "postgresql_prd" {
  source = "../../modules/composite/aws-postgresql"

  appname        = "billing"
  component_name = "db"
  environment    = "prd"
  identifier     = "v1"

  instance_class  = "db.r6g.large"
  master_password = var.db_password # In production, use a variable or secret manager

  vpc_name      = "prd-platform-vpc"
  kms_key_alias = "platform-rds-key"

  tags = {
    Owner      = "BillingTeam"
    CostCenter = "9999"
  }
}

variable "db_password" {
  type      = string
  sensitive = true
}

output "db_endpoint" {
  value = module.postgresql_prd.db_instance_endpoint
}
