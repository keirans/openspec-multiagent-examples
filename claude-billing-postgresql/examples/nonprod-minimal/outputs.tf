output "db_instance_id" {
  description = "RDS instance identifier"
  value       = module.postgresql.db_instance_id
}

output "db_instance_endpoint" {
  description = "RDS instance connection endpoint (host:port)"
  value       = module.postgresql.db_instance_endpoint
}

output "db_instance_port" {
  description = "RDS instance port"
  value       = module.postgresql.db_instance_port
}

output "security_group_id" {
  description = "Security group ID of the RDS instance"
  value       = module.postgresql.security_group_id
}
