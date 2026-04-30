output "db_instance_id" {
  value = module.postgresql.db_instance_id
}

output "db_instance_endpoint" {
  value = module.postgresql.db_instance_endpoint
}

output "parameter_group_id" {
  description = "DB parameter group identifier — inspect to verify custom parameters"
  value       = module.postgresql.parameter_group_id
}
