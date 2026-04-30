variable "app_name" {
  type = string
}

variable "component_name" {
  type    = string
  default = "db"
}

variable "environment" {
  type = string
}

variable "identifier" {
  type = string
}

variable "vpc_name" {
  type = string
}

variable "subnet_filter_tags" {
  type    = map(string)
  default = {}
}

variable "kms_key_alias" {
  type = string
}

variable "log_bucket_name" {
  type = string
}

variable "monitoring_role_name" {
  type    = string
  default = ""
}

variable "engine_version" {
  type = string
}

variable "instance_class" {
  type = string
}

variable "allocated_storage" {
  type = number
}

variable "db_name" {
  type    = string
  default = ""
}

variable "username" {
  type    = string
  default = ""
}

variable "password" {
  type      = string
  default   = null
  sensitive = true
}

variable "ingress_cidr_blocks" {
  type    = list(string)
  default = []
}

variable "ingress_security_group_ids" {
  type    = list(string)
  default = []
}

variable "parameters" {
  type    = map(string)
  default = {}
}

variable "multi_az" {
  type    = bool
  default = null
}

variable "deletion_protection" {
  type    = bool
  default = null
}

variable "skip_final_snapshot" {
  type    = bool
  default = null
}

variable "backup_retention_period" {
  type    = number
  default = null
}

variable "performance_insights_enabled" {
  type    = bool
  default = null
}

variable "monitoring_interval" {
  type    = number
  default = null
}

variable "max_allocated_storage" {
  type    = number
  default = 0
}

variable "backup_window" {
  type    = string
  default = "03:00-04:00"
}

variable "maintenance_window" {
  type    = string
  default = "sun:05:00-sun:06:00"
}

variable "replicate_source_db" {
  type    = string
  default = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
