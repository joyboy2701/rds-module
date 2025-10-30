locals {
  #  port                 = var.port == "" ? var.engine == "aurora-postgresql" ? "5432" : "3306" : var.port
  #  master_password      = var.password == "" ? random_password.master_password.result : var.password
  #  db_subnet_group_name = var.db_subnet_group_name == "" ? join("", aws_db_subnet_group.this.*.name) : var.db_subnet_group_name
  backtrack_window = (var.engine == "aurora-mysql" || var.engine == "aurora") && var.engine_mode != "serverless" ? var.backtrack_window : 0

  #  rds_enhanced_monitoring_arn  = join("", aws_iam_role.rds_enhanced_monitoring.*.arn)
  #  rds_enhanced_monitoring_name = join("", aws_iam_role.rds_enhanced_monitoring.*.name)

  #  rds_security_group_id = join("", aws_security_group.this.*.id)

  #  name = "aurora-${var.name}"
}

# Random string to use as master password unless one is specified

resource "random_password" "master_password" {
  length  = 16
  special = false
}

resource "aws_security_group" "this_db_access" {
  vpc_id      = var.vpc_id
  name        = "allow_db_access-${var.project}"
  description = "Allow access from somewwhere to database"

  egress  {
    from_port   = var.port
    to_port     = var.port
    protocol    = "tcp"
    description = "my sql out"
    cidr_blocks = ["10.20.0.0/16"]
  }

}

# resource "aws_secretsmanager_secret" "secret" {
#   name = "${var.project}/dbadminpassword"
#   tags = {
#     Name           = "dbadminpassword-${var.project}"
#     Environment    = var.environment
#     Project        = var.project
#     generationdate = "${timestamp()}"
#   }
#   kms_key_id = var.kms_key_id
# }

# resource "aws_secretsmanager_secret_version" "secret" {
#   secret_id     = aws_secretsmanager_secret.secret.id
#   secret_string = "{\"username\":\"${var.username}\",\"password\":\"${random_password.master_password.result}\"}"
# }


/*
resource "aws_db_subnet_group" "this" {
 #count = "${var.db_subnet_group_name}" == "" ? 1 : 0

  name        = "${var.name}-subnetgroup"
  description = "For Aurora cluster ${var.name}"
  subnet_ids  = "${var.subnets}"

    tags = {
    Name = "subnetGroup-${var.instance_name}-${var.environment}"
    Environment = "${var.environment}"
    Project = "${var.project}"
  }
}
*/



resource "aws_rds_cluster" "this" {
  #global_cluster_identifier           = "${var.global_cluster_identifier"
  cluster_identifier            = var.name
  replication_source_identifier = var.replication_source_identifier
  source_region                 = var.source_region
  engine                        = var.engine
  engine_mode                   = var.engine_mode
  engine_version                = var.engine_version
  enable_http_endpoint          = var.enable_http_endpoint
  kms_key_id                    = var.kms_key_id
  database_name                 = var.database_name
  # master_username               = var.username
  # master_password               = random_password.master_password.result
  manage_master_user_password   = true
  final_snapshot_identifier    = "${var.final_snapshot_identifier_prefix}-${var.name}-${random_id.snapshot_identifier.hex}"
  skip_final_snapshot          = var.skip_final_snapshot
  deletion_protection          = var.deletion_protection
  backup_retention_period      = var.backup_retention_period
  preferred_backup_window      = var.preferred_backup_window
  preferred_maintenance_window = var.preferred_maintenance_window
  port                         = var.port
  db_subnet_group_name         = var.subnetgroup
  #vpc_security_group_ids              = aws_security_group.this.id},${var.vpc_security_group_ids
  vpc_security_group_ids              = [aws_security_group.this.id]
  snapshot_identifier                 = var.snapshot_identifier
  storage_encrypted                   = var.storage_encrypted
  apply_immediately                   = var.apply_immediately
  db_cluster_parameter_group_name     = var.db_cluster_parameter_group_name
  iam_database_authentication_enabled = var.iam_database_authentication_enabled
  backtrack_window                    = local.backtrack_window
  copy_tags_to_snapshot               = var.copy_tags_to_snapshot
  iam_roles                           = var.iam_roles

  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports

  tags = {
    Name        = "cluster-${var.instance_name}-${var.environment}"
    Environment = var.environment
    Project     = var.project
    backupplan  = var.backuptag
  }


}

resource "aws_rds_cluster_instance" "this" {
  count = var.replica_count

  identifier           = "${var.name}-${count.index + 1}"
  cluster_identifier   = aws_rds_cluster.this.id
  engine               = var.engine
  engine_version       = var.engine_version
  instance_class       = var.instance_type
  publicly_accessible  = var.publicly_accessible
  db_subnet_group_name = var.subnetgroup
  #db_subnet_group_name            = "${aws_db_subnet_group.this.name}"
  db_parameter_group_name      = var.db_parameter_group_name
  preferred_maintenance_window = var.preferred_maintenance_window
  apply_immediately            = var.apply_immediately
  monitoring_role_arn          = var.rds_enhanced_monitoring_arn
  monitoring_interval          = var.monitoring_interval
  auto_minor_version_upgrade   = true
  promotion_tier               = 0
  performance_insights_enabled = var.performance_insights_enabled
  #performance_insights_kms_key_id = "${var.performance_insights_kms_key_id}"
  ca_cert_identifier = var.ca_cert_identifier

  tags = {
    Name        = "writerdb-${var.instance_name}-${var.environment}"
    Environment = var.environment
    Project     = var.project
    backupplan  = "rdsdaily"
  }
}
/*
resource "aws_rds_cluster_instance" "this_bi" {
  count = var.replica_scale_enabled ? 1 : 0
  depends_on = [aws_rds_cluster_instance.this]
  identifier                      = "${var.name}-${count.index + 2}"
  #replicate_source_db             = "${aws_rds_cluster_instance.this.identifier}"
  cluster_identifier              = aws_rds_cluster.this.id
  engine                          =  var.engine
  engine_version                  = var.engine_version
  instance_class                  = var.replica_instance_type
  publicly_accessible             = var.publicly_accessible
  db_subnet_group_name            = var.subnetgroup
  #db_subnet_group_name            = "${aws_db_subnet_group.this.name}"
  db_parameter_group_name         = var.db_parameter_group_name
  preferred_maintenance_window    = var.preferred_maintenance_window
  apply_immediately               = var.apply_immediately
  monitoring_role_arn             = var.rds_enhanced_monitoring_arn
  monitoring_interval             = var.monitoring_interval
  auto_minor_version_upgrade      = var.auto_minor_version_upgrade
  promotion_tier                  = 5
  performance_insights_enabled    = var.performance_insights_enabled
  #performance_insights_kms_key_id = "${var.performance_insights_kms_key_id}"
  ca_cert_identifier              = var.ca_cert_identifier

  tags = {
    Name = "${var.instance_name}-${var.environment}-${count.index + 2}"
    Environment = var.environment
    Project = var.project
  }
}
*/
resource "random_id" "snapshot_identifier" {
  keepers = {
    id = var.name
  }

  byte_length = 4
}



resource "aws_appautoscaling_target" "read_replica_count" {
  #  count = var.replica_scale_enabled ? 1 : 0

  max_capacity       = var.replica_scale_max
  min_capacity       = var.replica_scale_min
  resource_id        = "cluster:${aws_rds_cluster.this.cluster_identifier}"
  scalable_dimension = "rds:cluster:ReadReplicaCount"
  service_namespace  = "rds"
}

resource "aws_security_group" "this" {
  #count = "${var.create_security_group}" ? 1 : 0

  #name_prefix = "${var.name}-"
  vpc_id = var.vpc_id
  name   = "${var.instance_name}-databasesecuritygroup-${var.environment}"
  #description = "${var.security_group_description}"
  description = "database security group"

  tags = {
    Name        = "dbsecurity-group${var.instance_name}-${var.environment}"
    Environment = var.environment
    Project     = var.project
  }
}

resource "aws_security_group_rule" "default_ingress" {
  #count = var.create_security_group ? length(var.allowed_security_groups) : 0

  description = "From allowed SGs"

  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.this_db_access.id
  security_group_id        = aws_security_group.this.id
}

resource "aws_security_group_rule" "sg_ingress" {
  count = length(var.allowed_security_groups) > 0 ? length(var.allowed_security_groups) : 0

  description = "From allowed SGs"

  type                     = "ingress"
  from_port                = var.port
  to_port                  = var.port 
  protocol                 = "tcp"
  source_security_group_id = var.allowed_security_groups[count.index]
  security_group_id        = aws_security_group.this.id
}

resource "aws_security_group_rule" "cidr_ingress" {
  #count = var.create_security_group && length(var.allowed_cidr_blocks) > 0 ? 1 : 0

  description = "From allowed CIDRs"

  type              = "ingress"
  from_port         = var.port
  to_port           = var.port
  protocol          = "tcp"
  cidr_blocks       = var.allowed_cidr_blocks
  security_group_id = aws_security_group.this.id
}


resource "aws_security_group_rule" "all_egress" {
  #count = var.create_security_group && length(var.allowed_cidr_blocks) > 0 ? 1 : 0
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  description       = "all out"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.this.id
}

/*
resource "aws_iam_role" "backup" {
  name               = "RDS-Backup-${var.environment}"
  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": ["sts:AssumeRole"],
      "Effect": "allow",
      "Principal": {
        "Service": ["backup.amazonaws.com"]
      }
    }
  ]
}
POLICY
}
resource "aws_iam_role_policy_attachment" "backup" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup.name
}
resource "aws_kms_key" "backup" {
  description         = "AWS KMS key for rds backup "
  enable_key_rotation = true
}
resource "aws_backup_vault" "backup" {
  name        = "rds_backup_vault-${var.environment}"
  kms_key_arn = aws_kms_key.backup.arn
}
resource "aws_backup_plan" "backup" {
  name = "rds_backup_plan-${var.environment}"

  rule {
    rule_name         = "tf_rds_backup_rule"
    target_vault_name = "vault-name"
    schedule          = "cron(0 12 * * ? *)"
  }
}
resource "aws_backup_selection" "backup" {
  iam_role_arn = aws_iam_role.backup.arn
  name         = "rds_backup_selection-${var.environment}"
  plan_id      = aws_backup_plan.backup.id

  resources = [
    aws_rds_cluster.this.arn
  ]
}

*/