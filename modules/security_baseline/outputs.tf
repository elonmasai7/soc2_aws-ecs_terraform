output "logs_kms_key_arn" {
  description = "KMS key encrypting logs and alert topics."
  value       = module.logs_key.arn
}

output "alerts_topic_arn" {
  description = "SNS topic receiving security and availability alerts."
  value       = aws_sns_topic.alerts.arn
}

output "audit_bucket" {
  description = "Name of the audit log bucket."
  value       = module.audit_bucket.id
}
