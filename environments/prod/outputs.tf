output "application_url" {
  description = "Public HTTPS URL of the application."
  value       = module.application.url
}

output "ecr_repository_url" {
  description = "Repository the application pipeline pushes to."
  value       = module.application.ecr_repository_url
}

output "ecs" {
  description = "Names the application deploy workflow needs."
  value = {
    cluster     = module.application.cluster_name
    service     = module.application.service_name
    task_family = module.application.task_family
  }
}

output "github_role_arns" {
  description = "Role ARNs for GitHub Actions variables: plan, apply, deploy."
  value       = module.github_oidc.role_arns
}

output "vanta_role_arn" {
  description = "Role ARN to paste into the Vanta AWS connection."
  value       = module.vanta.role_arn
}

output "audit_bucket" {
  description = "Audit log bucket."
  value       = module.security_baseline.audit_bucket
}

output "database_address" {
  description = "Database endpoint hostname."
  value       = module.database.address
}
