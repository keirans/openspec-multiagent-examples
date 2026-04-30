variable "appname" {
  description = "Application alias"
  type        = string
}

variable "component_name" {
  description = "Cloud component alias"
  type        = string
}

variable "environment" {
  description = "Service tier (dev, uat, prd, tst)"
  type        = string
}

variable "identifier" {
  description = "Unique build ID"
  type        = string
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
}

variable "master_password" {
  description = "Master password for the database"
  type        = string
  sensitive   = true
}

variable "vpc_name" {
  description = "Name of the VPC to lookup"
  type        = string
}

variable "kms_key_alias" {
  description = "Alias of the KMS key for encryption"
  type        = string
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
