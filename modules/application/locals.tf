locals {
  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition
  region     = data.aws_region.current.name

  container_name = "app"

  access_logs_bucket_name = "${var.name}-alb-logs-${local.account_id}"
  access_logs_bucket_arn  = "arn:${local.partition}:s3:::${local.access_logs_bucket_name}"

  waf_managed_rule_groups = {
    for index, group in [
      "AWSManagedRulesAmazonIpReputationList",
      "AWSManagedRulesCommonRuleSet",
      "AWSManagedRulesKnownBadInputsRuleSet",
      "AWSManagedRulesSQLiRuleSet",
    ] : group => 10 + index
  }

  container_definitions = [{
    name                   = local.container_name
    image                  = "${aws_ecr_repository.this.repository_url}:${var.container.initial_image_tag}"
    essential              = true
    readonlyRootFilesystem = true
    stopTimeout            = 30
    portMappings           = [{ containerPort = var.container.port, protocol = "tcp" }]

    linuxParameters = {
      initProcessEnabled = true
      capabilities       = { drop = ["ALL"] }
    }

    environment = [
      { name = "DB_HOST", value = var.database.host },
      { name = "DB_PORT", value = tostring(var.database.port) },
      { name = "DB_NAME", value = var.database.name },
      { name = "DB_SSLMODE", value = "require" },
    ]

    secrets = [
      { name = "DB_USER", valueFrom = "${var.database.secret_arn}:username::" },
      { name = "DB_PASSWORD", valueFrom = "${var.database.secret_arn}:password::" },
    ]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.service.name
        awslogs-region        = local.region
        awslogs-stream-prefix = local.container_name
      }
    }
  }]

  alarms = {
    alb-target-5xx = {
      namespace           = "AWS/ApplicationELB"
      metric_name         = "HTTPCode_Target_5XX_Count"
      dimensions          = { LoadBalancer = aws_lb.this.arn_suffix }
      statistic           = "Sum"
      period              = 60
      evaluation_periods  = 5
      threshold           = 10
      comparison_operator = "GreaterThanOrEqualToThreshold"
    }
    unhealthy-targets = {
      namespace           = "AWS/ApplicationELB"
      metric_name         = "UnHealthyHostCount"
      dimensions          = { LoadBalancer = aws_lb.this.arn_suffix, TargetGroup = aws_lb_target_group.this.arn_suffix }
      statistic           = "Maximum"
      period              = 60
      evaluation_periods  = 3
      threshold           = 1
      comparison_operator = "GreaterThanOrEqualToThreshold"
    }
    ecs-cpu-high = {
      namespace           = "AWS/ECS"
      metric_name         = "CPUUtilization"
      dimensions          = { ClusterName = aws_ecs_cluster.this.name, ServiceName = aws_ecs_service.this.name }
      statistic           = "Average"
      period              = 60
      evaluation_periods  = 5
      threshold           = 85
      comparison_operator = "GreaterThanOrEqualToThreshold"
    }
    ecs-memory-high = {
      namespace           = "AWS/ECS"
      metric_name         = "MemoryUtilization"
      dimensions          = { ClusterName = aws_ecs_cluster.this.name, ServiceName = aws_ecs_service.this.name }
      statistic           = "Average"
      period              = 60
      evaluation_periods  = 5
      threshold           = 85
      comparison_operator = "GreaterThanOrEqualToThreshold"
    }
  }
}
