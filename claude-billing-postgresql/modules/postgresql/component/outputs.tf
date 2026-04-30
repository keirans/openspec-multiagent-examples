output "db_instance_id" {
  description = "RDS instance identifier"
  value       = aws_db_instance.postgresql.id
}

output "db_instance_arn" {
  description = "RDS instance ARN"
  value       = aws_db_instance.postgresql.arn
}

output "db_instance_endpoint" {
  description = "RDS instance connection endpoint (host:port)"
  value       = aws_db_instance.postgresql.endpoint
}

output "db_instance_port" {
  description = "RDS instance port"
  value       = aws_db_instance.postgresql.port
}

output "db_subnet_group_id" {
  description = "DB subnet group identifier"
  value       = aws_db_subnet_group.subnet_group.id
}

output "security_group_id" {
  description = "ID of the security group attached to the RDS instance"
  value       = aws_security_group.postgresql.id
}

output "parameter_group_id" {
  description = "DB parameter group identifier"
  value       = aws_db_parameter_group.parameter_group.id
}
