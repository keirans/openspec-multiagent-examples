# --- Naming ---

variable "app_name" {
  description = "Application alias used in resource naming (e.g. sqd, guac)"
  type        = string
}

variable "component_name" {
  description = "Component alias used in resource naming (e.g. db, asg)"
  type        = string
}

variable "environment" {
  description = "Environment tier: nonprod or prod. Controls safe defaults for Multi-AZ, deletion protection, backup retention, and monitoring."
  type        = string
  validation {
    condition     = contains(["nonprod", "prod"], var.environment)
    error_message = "environment must be one of: nonprod, prod"
  }
}

variable "identifier" {
  description = "Unique build identifier appended to resource names (e.g. feat-123, bld-99)"
  type        = string
}

# --- Engine ---

variable "engine_version" {
  description = "PostgreSQL engine version (e.g. 15.4, 14.9)"
  type        = string
}

variable "instance_class" {
  description = "RDS instance class (e.g. db.t3.micro, db.r6g.large)"
  type        = string
}

variable "allocated_storage" {
  description = "Initial allocated storage in GiB"
  type        = number
}

# --- Database ---

variable "db_name" {
  description = "Name of the initial database on the instance. Leave empty for read replicas (inherited from source)."
  type        = string
  default     = ""
}

variable "username" {
  description = "Master username for the database. Leave empty for read replicas (inherited from source)."
  type        = string
  default     = ""
}

variable "password" {
  description = "Master password. When null (default), AWS Secrets Manager manages the password via manage_master_user_password. Cannot be used alongside manage_master_user_password."
  type        = string
  default     = null
  sensitive   = true
}

# --- Networking ---

variable "subnet_ids" {
  description = "List of subnet IDs for the DB subnet group. Minimum two subnets in different AZs."
  type        = list(string)
}

variable "vpc_id" {
  description = "VPC ID in which to create the RDS security group"
  type        = string
}

variable "ingress_cidr_blocks" {
  description = "CIDR ranges allowed to connect to PostgreSQL on port 5432"
  type        = list(string)
  default     = []
}

variable "ingress_security_group_ids" {
  description = "Security group IDs allowed to connect to PostgreSQL on port 5432"
  type        = list(string)
  default     = []
}

# --- Encryption ---

variable "kms_key_id" {
  description = "KMS key ARN or ID for RDS storage encryption and Performance Insights. Required."
  type        = string
}

# --- Parameters ---

variable "parameters" {
  description = "Map of custom PostgreSQL parameter names to values. Merged with platform defaults. Note: rds.force_ssl is always set to 1 and cannot be overridden."
  type        = map(string)
  default     = {}
}

# --- Environment-Aware Overrides ---

variable "multi_az" {
  description = "Override Multi-AZ deployment. Defaults: nonprod=false, prod=true."
  type        = bool
  default     = null
}

variable "deletion_protection" {
  description = "Override deletion protection. Defaults: nonprod=false, prod=true."
  type        = bool
  default     = null
}

variable "skip_final_snapshot" {
  description = "Override final snapshot behaviour on destroy. Defaults: nonprod=true, prod=false."
  type        = bool
  default     = null
}

variable "backup_retention_period" {
  description = "Override automated backup retention in days. Defaults: nonprod=1, prod=7."
  type        = number
  default     = null
}

variable "performance_insights_enabled" {
  description = "Override Performance Insights. Defaults: nonprod=false, prod=true."
  type        = bool
  default     = null
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds. Valid values: 0, 1, 5, 10, 15, 30, 60. Defaults: nonprod=0 (disabled), prod=60."
  type        = number
  default     = null
  validation {
    condition     = var.monitoring_interval == null || contains([0, 1, 5, 10, 15, 30, 60], var.monitoring_interval)
    error_message = "monitoring_interval must be one of: 0, 1, 5, 10, 15, 30, 60"
  }
}

variable "monitoring_role_arn" {
  description = "IAM role ARN for enhanced monitoring. Required when effective monitoring_interval > 0."
  type        = string
  default     = ""
}

variable "max_allocated_storage" {
  description = "Maximum storage in GiB for RDS storage autoscaling. Set to 0 to disable. Must be greater than allocated_storage when enabled."
  type        = number
  default     = 0
}

variable "backup_window" {
  description = "Daily automated backup window in UTC (hh24:mi-hh24:mi format)"
  type        = string
  default     = "03:00-04:00"
}

variable "maintenance_window" {
  description = "Weekly maintenance window (ddd:hh24:mi-ddd:hh24:mi format)"
  type        = string
  default     = "sun:05:00-sun:06:00"
}

variable "replicate_source_db" {
  description = "ARN or identifier of the source DB instance to replicate. When set, engine/username/password/db_name are inherited from the source instance."
  type        = string
  default     = ""
}

# --- Tagging ---

variable "tags" {
  description = "Additional tags applied to all resources. Merged with module-managed tags; caller-supplied tags take precedence."
  type        = map(string)
  default     = {}
}
