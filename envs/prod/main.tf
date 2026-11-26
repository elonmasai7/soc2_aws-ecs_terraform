locals {
  name = "${var.name}-${var.environment}"
}

module "security_baseline" {
  source      = "../../modules/security_baseline"
  name        = local.name
  alert_email = var.alert_email
}

module "network" {
  source             = "../../modules/network"
  name               = local.name
  vpc_cidr           = var.vpc_cidr
  logs_kms_key_arn   = module.security_baseline.logs_kms_key_arn
  single_nat_gateway = var.single_nat_gateway
}

module "data" {
  source           = "../../modules/data"
  name             = local.name
  vpc_id           = module.network.vpc_id
  data_subnet_ids  = module.network.data_subnet_ids
  app_sg_id        = module.network.app_sg_id
  logs_kms_key_arn = module.security_baseline.logs_kms_key_arn
  alarm_topic_arn  = module.security_baseline.security_topic_arn
}

module "app" {
  source             = "../../modules/app"
  name               = local.name
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids
  app_sg_id          = module.network.app_sg_id
  domain_name        = var.domain_name
  hosted_zone_name   = var.hosted_zone_name
  logs_kms_key_arn   = module.security_baseline.logs_kms_key_arn
  alarm_topic_arn    = module.security_baseline.security_topic_arn
  db_secret_arn      = module.data.master_secret_arn
  db_kms_key_arn     = module.data.kms_key_arn
  db_host            = module.data.address
  db_port            = module.data.port
  db_name            = module.data.db_name
  container_port     = var.container_port
  health_check_path  = var.health_check_path
  cpu_architecture   = var.cpu_architecture
}

module "github_oidc" {
  source             = "../../modules/github_oidc"
  github_org         = var.github_org
  infra_repo         = var.infra_repo
  app_repo           = var.app_repo
  state_bucket_name  = var.state_bucket_name
  state_kms_key_arn  = var.state_kms_key_arn
  ecr_repository_arn = module.app.ecr_repository_arn
  ecs_service_arn    = module.app.service_arn
  ecs_role_arns      = [module.app.execution_role_arn, module.app.task_role_arn]
}

module "vanta" {
  source      = "../../modules/vanta"
  external_id = var.vanta_external_id
}
