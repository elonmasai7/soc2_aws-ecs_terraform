module "application" {
  source = "../../modules/application"

  name                   = local.name
  vpc_id                 = module.network.vpc_id
  public_subnet_ids      = module.network.subnet_ids["public"]
  private_subnet_ids     = module.network.subnet_ids["private"]
  alb_security_group_id  = aws_security_group.alb.id
  task_security_group_id = aws_security_group.tasks.id
  domain_name            = var.domain_name
  hosted_zone_name       = var.hosted_zone_name
  logs_kms_key_arn       = module.security_baseline.logs_kms_key_arn
  alarm_topic_arn        = module.security_baseline.alerts_topic_arn
  container              = var.container

  database = {
    host        = module.database.address
    port        = module.database.port
    name        = module.database.database_name
    secret_arn  = module.database.master_secret_arn
    kms_key_arn = module.database.kms_key_arn
  }
}
