variable "app_name" {
  description = "Application alias for resource naming (e.g. sqd)"
  type        = string
}

variable "identifier" {
  description = "Unique build identifier (e.g. feat-123)"
  type        = string
}

variable "vpc_name" {
  description = "Name tag of the target VPC"
  type        = string
}

variable "kms_key_alias" {
  description = "KMS key alias for RDS encryption (e.g. alias/platform-rds)"
  type        = string
}

variable "log_bucket_name" {
  description = "S3 bucket name for RDS log exports"
  type        = string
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
