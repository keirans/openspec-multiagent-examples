module "postgresql" {
  source = "../../modules/postgresql/composite"

  # Naming
  app_name       = var.app_name
  component_name = "db"
  environment    = "nonprod"
  identifier     = var.identifier

  # Platform resource lookups
  vpc_name           = var.vpc_name
  subnet_filter_tags = { Tier = "data" }
  kms_key_alias      = var.kms_key_alias
  log_bucket_name    = var.log_bucket_name

  # Engine
  engine_version    = "15.4"
  instance_class    = "db.t3.micro"
  allocated_storage = 20

  # Database
  db_name  = var.db_name
  username = var.username

  # Networking — allow connections from application security group
  ingress_security_group_ids = var.app_security_group_ids

  tags = var.tags
}
