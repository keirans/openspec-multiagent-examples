variable "app_name" {
  description = "Application alias for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment tier: nonprod or prod"
  type        = string
}

variable "identifier" {
  description = "Unique build identifier for the primary instance (replica gets -replica suffix)"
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

variable "engine_version" {
  description = "PostgreSQL engine version — must match the primary instance"
  type        = string
  default     = "15.4"
}

variable "primary_db_instance_arn" {
  description = "ARN or identifier of the primary RDS instance to replicate"
  type        = string
}

variable "replica_instance_class" {
  description = "RDS instance class for the replica (can differ from primary)"
  type        = string
  default     = "db.t3.medium"
}

variable "allocated_storage" {
  description = "Storage in GiB for the replica. Must be >= primary allocated_storage."
  type        = number
  default     = 20
}

variable "app_security_group_ids" {
  description = "Security group IDs allowed to connect to the replica on port 5432"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
