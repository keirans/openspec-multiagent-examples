output "db_instance_identifier" {
  description = "The RDS instance identifier"
  value       = aws_db_instance.postgresql.identifier
}

output "db_instance_address" {
  description = "The address of the RDS instance"
  value       = aws_db_instance.postgresql.address
}

output "db_instance_endpoint" {
  description = "The connection endpoint"
  value       = aws_db_instance.postgresql.endpoint
}

output "db_instance_port" {
  description = "The database port"
  value       = aws_db_instance.postgresql.port
}

output "db_instance_username" {
  description = "The master username for the database"
  value       = aws_db_instance.postgresql.username
}

output "db_instance_name" {
  description = "The database name"
  value       = aws_db_instance.postgresql.db_name
}

output "security_group_id" {
  description = "The ID of the security group created for the RDS instance"
  value       = aws_security_group.postgresql.id
}
