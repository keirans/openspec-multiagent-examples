resource "aws_rds_subnet_group" "postgresql" {
  name       = "${var.appname}_${var.component_name}_${var.environment}${local.identifier_suffix}"
  subnet_ids = var.subnet_ids

  description = "Subnet group for ${var.appname} ${var.component_name} ${var.environment} PostgreSQL"

  tags = merge(
    {
      Name        = "${var.appname}-${var.component_name}-${var.environment}${local.identifier_suffix}-subnet-group"
      Environment = var.environment
      Component   = var.component_name
    },
    var.tags
  )
}