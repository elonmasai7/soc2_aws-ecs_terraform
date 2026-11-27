output "role_arns" {
  description = "Role ARNs keyed by purpose: plan, apply, deploy."
  value       = { for purpose, role in aws_iam_role.this : purpose => role.arn }
}
