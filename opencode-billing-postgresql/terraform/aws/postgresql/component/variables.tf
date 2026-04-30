variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "appname" {
  description = "Application name (used in resource naming)"
  type        = string
  default     = "app"
}

variable "component_name" {
  description = "Component name for resource naming"
  type        = string
  default     = "db"
}

variable "environment" {
  description = "Environment name (dev, uat, tst, prd)"
  type        = string
  validation {
    condition     = contains(["dev", "uat", "tst", "prd"], var.environment)
    error_message = "Environment must be one of: dev, uat, tst, prd."
  }
}

variable "identifier" {
  description = "Unique identifier for build"
  type        = string
  default     = ""
}

variable "vpc_id" {
  description = "VPC ID for security group"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for database subnet group"
  type        = list(string)
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = null
}

variable "instance_class" {
  description = "Database instance class"
  type        = string
  default     = null
}

variable "allocated_storage" {
  description = "Allocated storage in GB"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum allocated storage in GB"
  type        = number
  default     = 100
}

variable "engine_version" {
  description = "PostgreSQL engine version"
  type        = string
  default     = "15.4"
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "encrypt_at_rest" {
  description = "Enable encryption at rest"
  type        = bool
  default     = false
}

variable "kms_key_id" {
  description = "KMS key ID for encryption at rest"
  type        = string
  default     = null
}

variable "encrypt_in_transit" {
  description = "Require encryption in transit"
  type        = bool
  default     = false
}

variable "iam_authentication" {
  description = "Enable IAM authentication"
  type        = bool
  default     = false
}

variable "db_security_groups" {
  description = "Additional DB security groups"
  type        = list(string)
  default     = []
}

variable "enable_query_log" {
  description = "Enable query logging"
  type        = bool
  default     = false
}

variable "enable_performance_insights" {
  description = "Enable Performance Insights"
  type        = bool
  default     = false
}

variable "performance_insights_retention" {
  description = "Performance Insights retention period in days"
  type        = number
  default     = 7
}

variable "backup_retention_days" {
  description = "Backup retention days"
  type        = number
  default     = 1
}

variable "backup_window" {
  description = "Preferred backup window (UTC)"
  type        = string
  default     = "03:00-04:00"
}

variable "maintenance_window" {
  description = "Preferred maintenance window (UTC)"
  type        = string
  default     = "mon:04:00-mon:05:00"
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on deletion"
  type        = bool
  default     = true
}

variable "db_parameter_group_name" {
  description = "Custom DB parameter group name"
  type        = string
  default     = null
}

variable "db_parameter_group_family" {
  description = "DB parameter group family"
  type        = string
  default     = "postgres15"
}

variable "custom_parameters" {
  description = "Custom database parameters"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "master_username" {
  description = "Master database username"
  type        = string
  default     = "postgres"
}

variable "master_password" {
  description = "Master database password"
  type        = string
  sensitive   = true
}