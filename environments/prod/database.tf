module "database" {
  source = "../../modules/database"

  name               = local.name
  subnet_ids         = module.network.subnet_ids["data"]
  security_group_ids = [aws_security_group.database.id]
  logs_kms_key_arn   = module.security_baseline.logs_kms_key_arn
  alarm_topic_arn    = module.security_baseline.alerts_topic_arn
}
