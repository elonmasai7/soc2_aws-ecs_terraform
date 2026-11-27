locals {
  partition   = data.aws_partition.current.partition
  issuer_host = "token.actions.githubusercontent.com"

  infra_subject       = "repo:${var.organization}/${var.infra_repository}"
  application_subject = "repo:${var.organization}/${var.application_repository}"

  trusted_subjects = {
    plan = [
      "${local.infra_subject}:pull_request",
      "${local.infra_subject}:ref:refs/heads/main",
    ]
    apply  = ["${local.infra_subject}:environment:${var.deployment_environment}"]
    deploy = ["${local.application_subject}:environment:${var.deployment_environment}"]
  }

  role_names = {
    plan   = "github-terraform-plan"
    apply  = "github-terraform-apply"
    deploy = "github-application-deploy"
  }
}
