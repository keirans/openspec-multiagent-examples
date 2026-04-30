module "postgresql_replica" {
  source = "../../modules/postgresql/composite"

  # Naming
  app_name       = var.app_name
  component_name = "db"
  environment    = var.environment
  identifier     = "${var.identifier}-replica"

  # Platform resource lookups
  vpc_name           = var.vpc_name
  subnet_filter_tags = { Tier = "data" }
  kms_key_alias      = var.kms_key_alias
  log_bucket_name    = var.log_bucket_name

  # Engine — must match the primary instance version
  engine_version    = var.engine_version
  instance_class    = var.replica_instance_class
  allocated_storage = var.allocated_storage

  # Replica source — engine, username, db_name, and password are inherited from the source.
  # Set this to the ARN or identifier of the primary DB instance.
  replicate_source_db = var.primary_db_instance_arn

  # db_name and username are empty: inherited from the source instance
  db_name  = ""
  username = ""

  # Networking — replicas typically receive read traffic from the same application SGs
  ingress_security_group_ids = var.app_security_group_ids

  tags = var.tags
}
