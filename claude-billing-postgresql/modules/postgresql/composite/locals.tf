locals {
  # Extract resolved values from data sources into locals before passing to child module.
  # This ensures the composite never passes data source references directly into resource arguments.
  vpc_id     = data.aws_vpc.platform.id
  subnet_ids = data.aws_subnets.database.ids
  kms_key_id = data.aws_kms_key.rds.arn

  monitoring_role_arn = var.monitoring_interval != 0 && var.monitoring_role_name != "" ? data.aws_iam_role.monitoring[0].arn : ""
}
