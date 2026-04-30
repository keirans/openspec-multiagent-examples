data "aws_vpc" "platform" {
  filter {
    name   = "tag:Name"
    values = [var.vpc_name]
  }
}

data "aws_subnets" "database" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.platform.id]
  }

  filter {
    name   = "tag:Tier"
    values = ["Database"]
  }
}

data "aws_kms_key" "platform" {
  key_id = "alias/${var.kms_key_alias}"
}

module "postgresql" {
  source = "../../component/aws-postgresql"

  appname        = var.appname
  component_name = var.component_name
  environment    = var.environment
  identifier     = var.identifier

  instance_class  = var.instance_class
  master_password = var.master_password

  vpc_id     = data.aws_vpc.platform.id
  subnet_ids = data.aws_subnets.database.ids
  kms_key_id = data.aws_kms_key.platform.arn

  tags = var.tags
}
