module "postgresql" {
  source = "../../modules/postgresql/composite"

  # Naming
  app_name       = var.app_name
  component_name = "db"
  environment    = var.environment
  identifier     = var.identifier

  # Platform resource lookups
  vpc_name           = var.vpc_name
  subnet_filter_tags = { Tier = "data" }
  kms_key_alias      = var.kms_key_alias
  log_bucket_name    = var.log_bucket_name

  # Engine
  engine_version    = "15.4"
  instance_class    = var.instance_class
  allocated_storage = var.allocated_storage

  # Database
  db_name  = var.db_name
  username = var.username

  # Networking
  ingress_security_group_ids = var.app_security_group_ids

  # Custom PostgreSQL parameters
  # These are merged with the module default (rds.force_ssl = 1).
  # rds.force_ssl cannot be overridden — it is always enforced by the module.
  parameters = {
    # Memory — increase working memory for complex sort/join operations
    work_mem = "65536" # 64 MiB per sort/hash operation (default: 4096)

    # Shared memory — tune shared buffer pool (typically 25% of instance RAM)
    shared_buffers = "524288" # 512 MiB (unit is 8 kB pages; 524288 * 8kB = 4 GiB)

    # Logging — capture slow queries exceeding 1 second for analysis
    log_min_duration_statement = "1000" # milliseconds; -1 disables, 0 logs all

    # Connection management — log connections for audit trail
    log_connections = "1"

    # Checkpoint tuning — reduce WAL write pressure on busy instances
    checkpoint_completion_target = "0.9"

    # Planner — more accurate cost estimation for SSDs
    random_page_cost = "1.1" # Lower than default 4.0; appropriate for gp3 storage
  }

  tags = var.tags
}
