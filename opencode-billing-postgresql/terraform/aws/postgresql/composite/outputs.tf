output "db_instance_id" {
  description = "RDS instance ID"
  value       = module.postgresql.db_instance_id
}

output "db_instance_endpoint" {
  description = "RDS instance endpoint"
  value       = module.postgresql.db_instance_endpoint
}

output "db_instance_address" {
  description = "RDS instance address"
  value       = module.postgresql.db_instance_address
}

output "db_instance_port" {
  description = "RDS instance port"
  value       = module.postgresql.db_instance_port
}

output "db_subnet_group_name" {
  description = "DB subnet group name"
  value       = module.postgresql.db_subnet_group_name
}

output "db_security_group_id" {
  description = "DB security group ID"
  value       = module.postgresql.db_security_group_id
}

output "db_parameter_group_name" {
  description = "DB parameter group name"
  value       = module.postgresql.db_parameter_group_name
}