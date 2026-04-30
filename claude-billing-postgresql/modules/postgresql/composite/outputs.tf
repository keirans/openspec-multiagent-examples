output "db_instance_id" {
  description = "RDS instance identifier"
  value       = module.postgresql.db_instance_id
}

output "db_instance_arn" {
  description = "RDS instance ARN"
  value       = module.postgresql.db_instance_arn
}

output "db_instance_endpoint" {
  description = "RDS instance connection endpoint (host:port)"
  value       = module.postgresql.db_instance_endpoint
}

output "db_instance_port" {
  description = "RDS instance port"
  value       = module.postgresql.db_instance_port
}

output "db_subnet_group_id" {
  description = "DB subnet group identifier"
  value       = module.postgresql.db_subnet_group_id
}

output "security_group_id" {
  description = "ID of the security group attached to the RDS instance"
  value       = module.postgresql.security_group_id
}

output "parameter_group_id" {
  description = "DB parameter group identifier"
  value       = module.postgresql.parameter_group_id
}
