output "ecr_repository_arn" {
  description = "ARN of the container image repository."
  value       = aws_ecr_repository.this.arn
}

output "ecr_repository_url" {
  description = "URL of the container image repository."
  value       = aws_ecr_repository.this.repository_url
}

output "cluster_name" {
  description = "ECS cluster name."
  value       = aws_ecs_cluster.this.name
}

output "service_name" {
  description = "ECS service name."
  value       = aws_ecs_service.this.name
}

output "service_arn" {
  description = "ECS service ARN."
  value       = aws_ecs_service.this.id
}

output "task_family" {
  description = "ECS task definition family."
  value       = aws_ecs_task_definition.this.family
}

output "task_role_arns" {
  description = "Execution and task role ARNs that deployments may pass to ECS."
  value       = [aws_iam_role.execution.arn, aws_iam_role.task.arn]
}

output "url" {
  description = "Public HTTPS URL of the service."
  value       = "https://${var.domain_name}"
}
