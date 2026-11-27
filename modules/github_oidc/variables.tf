variable "organization" {
  description = "GitHub organization or user that owns the repositories."
  type        = string
}

variable "infra_repository" {
  description = "Repository containing this Terraform code."
  type        = string
}

variable "application_repository" {
  description = "Repository containing the application source."
  type        = string
}

variable "state_bucket_name" {
  description = "Terraform state bucket the plan and apply roles may use."
  type        = string
}

variable "state_kms_key_arn" {
  description = "KMS key encrypting the Terraform state bucket."
  type        = string
}

variable "ecr_repository_arn" {
  description = "Container repository the deploy role may push to."
  type        = string
}

variable "ecs_service_arn" {
  description = "ECS service the deploy role may update."
  type        = string
}

variable "ecs_task_role_arns" {
  description = "Execution and task roles the deploy role may pass to ECS."
  type        = list(string)
}

variable "deployment_environment" {
  description = "GitHub environment (with required reviewers) that gates apply and deploy."
  type        = string
  default     = "prod"
}
