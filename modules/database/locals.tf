locals {
  identifier             = "${var.name}-pg"
  parameter_group_family = "postgres${split(".", var.engine_version)[0]}"
  exported_logs          = toset(["postgresql", "upgrade"])

  alarms = {
    rds-cpu-high = {
      metric_name         = "CPUUtilization"
      statistic           = "Average"
      evaluation_periods  = 3
      threshold           = 80
      comparison_operator = "GreaterThanOrEqualToThreshold"
      treat_missing_data  = "notBreaching"
    }
    rds-free-storage-low = {
      metric_name         = "FreeStorageSpace"
      statistic           = "Minimum"
      evaluation_periods  = 2
      threshold           = var.low_storage_threshold_bytes
      comparison_operator = "LessThanThreshold"
      treat_missing_data  = "breaching"
    }
  }
}
