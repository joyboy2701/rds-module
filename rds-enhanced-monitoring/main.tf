
resource "aws_iam_role" "role" {
  name = "terraform-managed-${var.iam_role_name}"

  assume_role_policy = <<END_OF_POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "monitoring.rds.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
END_OF_POLICY
}

/*
data "aws_iam_policy_document" "monitoring_rds_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "rds_enhanced_monitoring" {
 # count = var.monitoring_interval > 0 ? 1 : 0

  name               = "rds-monitoring-role"
  assume_role_policy = "${data.aws_iam_policy_document.monitoring_rds_assume_role.json}"
}

*/

resource "aws_iam_role_policy_attachment" "rds_enhanced_monitoring" {
  #count = var.monitoring_interval > 0 ? 1 : 0

  role       = aws_iam_role.role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

#user running either needs to be admin or needs policy that allows passing of role