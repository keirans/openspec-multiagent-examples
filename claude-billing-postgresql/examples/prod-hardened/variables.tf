variable "app_name" {
  description = "Application alias for resource naming (e.g. sqd)"
  type        = string
}

variable "identifier" {
  description = "Unique build identifier (e.g. bld-99)"
  type        = string
}

variable "vpc_name" {
  description = "Name tag of the target VPC"
  type        = string
}

variable "kms_key_alias" {
  description = "KMS key alias for RDS encryption (e.g. alias/platform-rds-prod)"
  type        = string
}

variable "log_bucket_name" {
  description = "S3 bucket name for RDS log exports"
  type        = string
}

variable "monitoring_role_name" {
  description = "IAM role name for enhanced monitoring"
  type        = string
}

variable "instance_class" {
  description = "RDS instance class (e.g. db.r6g.large)"
  type        = string
  default     = "db.r6g.large"
}

variable "allocated_storage" {
  description = "Initial allocated storage in GiB"
  type        = number
  default     = 100
}

variable "max_allocated_storage" {
  description = "Maximum storage for autoscaling in GiB (0 to disable)"
  type        = number
  default     = 500
}

variable "db_name" {
  description = "Name of the initial database"
  type        = string
}

variable "username" {
  description = "Master database username"
  type        = string
}

variable "app_security_group_ids" {
  description = "Security group IDs of application components that need database access"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
