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
  instance_class    = "db.t3.medium"
  allocated_storage = 50

  # Database
  db_name  = var.db_name
  username = var.username

  # Networking
  ingress_security_group_ids = var.app_security_group_ids

  # Multi-AZ override for nonprod — enables HA testing against a non-production tier.
  # The nonprod environment default is multi_az = false. Setting it explicitly here
  # allows teams to validate failover behaviour without a production workload.
  multi_az = true

  tags = var.tags
}
