module "github_oidc" {
  source = "../../modules/github_oidc"

  organization           = var.github.organization
  infra_repository       = var.github.infra_repository
  application_repository = var.github.application_repository
  state_bucket_name      = var.state_bucket_name
  state_kms_key_arn      = var.state_kms_key_arn
  ecr_repository_arn     = module.application.ecr_repository_arn
  ecs_service_arn        = module.application.service_arn
  ecs_task_role_arns     = module.application.task_role_arns
}
