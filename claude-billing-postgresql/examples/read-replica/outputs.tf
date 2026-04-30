output "replica_instance_id" {
  description = "Read replica RDS instance identifier"
  value       = module.postgresql_replica.db_instance_id
}

output "replica_endpoint" {
  description = "Read replica connection endpoint"
  value       = module.postgresql_replica.db_instance_endpoint
}
