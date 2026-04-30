resource "aws_security_group" "postgresql" {
  name        = "${var.appname}_${var.component_name}_${var.environment}${local.identifier_suffix}"
  description = "Security group for ${var.appname} ${var.component_name} ${var.environment} PostgreSQL"
  vpc_id      = var.vpc_id

  ingress {
    description      = "PostgreSQL"
    from_port        = 5432
    to_port          = 5432
    protocol         = "tcp"
    cidr_blocks      = ["10.0.0.0/8"]
    ipv6_cidr_blocks = ["fd00::/8"]
  }

  egress {
    description      = "PostgreSQL outbound"
    from_port        = 5432
    to_port          = 5432
    protocol         = "tcp"
    cidr_blocks      = ["10.0.0.0/8"]
    ipv6_cidr_blocks = ["fd00::/8"]
  }

  tags = merge(
    {
      Name        = "${var.appname}-${var.component_name}-${var.environment}${local.identifier_suffix}"
      Environment = var.environment
      Component   = var.component_name
    },
    var.tags
  )
}