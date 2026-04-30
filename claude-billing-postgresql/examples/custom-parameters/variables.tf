variable "app_name" {
  description = "Application alias for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment tier: nonprod or prod"
  type        = string
}

variable "identifier" {
  description = "Unique build identifier"
  type        = string
}

variable "vpc_name" {
  description = "Name tag of the target VPC"
  type        = string
}

variable "kms_key_alias" {
  description = "KMS key alias for RDS encryption"
  type        = string
}

variable "log_bucket_name" {
  description = "S3 bucket name for RDS log exports"
  type        = string
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.r6g.xlarge"
}

variable "allocated_storage" {
  description = "Initial allocated storage in GiB"
  type        = number
  default     = 100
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
  description = "Security group IDs needing database access"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
