output "role_arn" {
  description = "Role ARN to paste into the Vanta AWS connection."
  value       = aws_iam_role.this.arn
}
