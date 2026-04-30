resource "aws_db_parameter_group" "postgresql" {
  name   = var.db_parameter_group_name != null ? var.db_parameter_group_name : "${var.appname}_${var.component_name}_${var.environment}${local.identifier_suffix}"
  family = var.db_parameter_group_family

  parameter {
    name  = "log_statement"
    value = var.enable_query_log ? "all" : "ddl"
  }

  parameter {
    name  = "log_min_duration_statement"
    value = var.enable_query_log ? "1000" : "-1"
  }

  description = "Parameter group for ${var.appname} ${var.component_name} ${var.environment} PostgreSQL"

  tags = merge(
    {
      Name        = "${var.appname}-${var.component_name}-${var.environment}${local.identifier_suffix}-params"
      Environment = var.environment
      Component   = var.component_name
    },
    var.tags
  )
}