locals {
  thresholds = {
    BufferCacheHitRatio              = min(max(var.BufferCacheHitRatio, 0), 100)
    CPUUtilizationThreshold          = min(max(var.cpu_utilization_threshold, 0), 100)
    SelectLatencyThreshold           = max(var.SelectLatency, 0)
    FreeableMemoryThreshold          = max(var.freeable_memory_threshold, 0)
    AuroraReplicaLagMaximumThreshold = max(var.AuroraReplicaLagMaximum_threshold, 0)
    LoginFailuresThreshold           = max(var.LoginFailures, 0)
  }
}

resource "aws_cloudwatch_metric_alarm" "BufferCacheHitRatio_too_low" {
  count = var.replica_count


  alarm_name          = "BufferCacheHitRatio_too_low_${var.name}-${count.index + 1}"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "BufferCacheHitRatio"
  namespace           = "AWS/RDS"
  period              = "600"
  statistic           = "Average"
  threshold           = local.thresholds["BufferCacheHitRatio"]
  alarm_description   = "Average database percentace of queries server from memory"
  alarm_actions       = [var.sns_topic]
  ok_actions          = [var.sns_topic]

  dimensions = {
    DBInstanceIdentifier = "${var.name}-${count.index + 1}"
  }
}

resource "aws_cloudwatch_metric_alarm" "cpu_utilization_too_high" {
  count = var.replica_count

  alarm_name          = "cpu_utilization_too_high_${var.name}-${count.index + 1}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "600"
  statistic           = "Average"
  threshold           = local.thresholds["CPUUtilizationThreshold"]
  alarm_description   = "Average database CPU utilization over last 10 minutes too high"
  alarm_actions       = [var.sns_topic]
  ok_actions          = [var.sns_topic]

  dimensions = {
    DBInstanceIdentifier = "${var.name}-${count.index + 1}"
  }
}

resource "aws_cloudwatch_metric_alarm" "LoginFailures" {
  count = var.replica_count

  alarm_name          = "LoginFailures_too_high_${var.name}-${count.index + 1}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "LoginFailures"
  namespace           = "AWS/RDS"
  period              = "60"
  statistic           = "Average"
  threshold           = local.thresholds["LoginFailuresThreshold"]
  alarm_description   = "failure to login to database"
  alarm_actions       = [var.sns_topic]
  ok_actions          = [var.sns_topic]

  dimensions = {
    DBInstanceIdentifier = "${var.name}-${count.index + 1}"
  }
}

resource "aws_cloudwatch_metric_alarm" "SelectLatency_too_high" {
  count = var.replica_count

  alarm_name          = "SelectLatency_too_high_${var.name}-${count.index + 1}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "SelectLatency"
  namespace           = "AWS/RDS"
  period              = "600"
  statistic           = "Average"
  threshold           = local.thresholds["SelectLatencyThreshold"]
  alarm_description   = "Average database disk queue depth over last 10 minutes too high, performance may suffer"
  alarm_actions       = [var.sns_topic]
  ok_actions          = [var.sns_topic]

  dimensions = {
    DBInstanceIdentifier = "${var.name}-${count.index + 1}"
  }
}

resource "aws_cloudwatch_metric_alarm" "AuroraReplicaLagMaximum" {
  count = var.replica_count

  alarm_name          = "AuroraReplicaLagMaximum_threshold_${var.name}-${count.index + 1}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "AuroraReplicaLagMaximum"
  namespace           = "AWS/RDS"
  period              = "600"
  statistic           = "Average"
  threshold           = local.thresholds["AuroraReplicaLagMaximumThreshold"]
  alarm_description   = "lag to read only replica"
  alarm_actions       = [var.sns_topic]
  ok_actions          = [var.sns_topic]

  dimensions = {
    DBInstanceIdentifier = "${var.name}-${count.index + 1}"
  }
}

resource "aws_cloudwatch_metric_alarm" "freeable_memory_threshold" {
  count = var.replica_count

  alarm_name          = "freeable_memory_too_low_${var.name}-${count.index + 1}"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "FreeableMemory"
  namespace           = "AWS/RDS"
  period              = "600"
  statistic           = "Average"
  threshold           = local.thresholds["FreeableMemoryThreshold"]
  alarm_description   = "system freeable memory"
  alarm_actions       = [var.sns_topic]
  ok_actions          = [var.sns_topic]

  dimensions = {
    DBInstanceIdentifier = "${var.name}-${count.index + 1}"
  }
}

