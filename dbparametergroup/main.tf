resource "aws_db_parameter_group" "this" {
  # count = var.create && false == var.use_name_prefix ? 1 : 0

  name        = var.name
  description = var.description
  family      = var.family

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name         = parameter.key
      value        = parameter.value
      apply_method = "pending-reboot"
    }
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = var.instance_name
    Environment = var.environment
    Project     = var.project
  }
}


resource "aws_rds_cluster_parameter_group" "this" {
  # count = var.create && false == var.use_name_prefix ? 1 : 0

  name        = "cluster-${var.name}"
  description = var.description
  family      = var.family

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name         = parameter.key
      value        = parameter.value
      apply_method = "pending-reboot"
    }
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = var.instance_name
    Environment = var.environment
    Project     = var.project
  }
}