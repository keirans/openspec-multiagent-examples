output "db_instance_endpoint" {
  description = "The connection endpoint"
  value       = module.postgresql.db_instance_endpoint
}

output "db_instance_identifier" {
  description = "The RDS instance identifier"
  value       = module.postgresql.db_instance_identifier
}
