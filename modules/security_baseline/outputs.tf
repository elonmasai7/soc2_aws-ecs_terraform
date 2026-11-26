output "logs_kms_key_arn" { value = aws_kms_key.logs.arn }
output "security_topic_arn" { value = aws_sns_topic.security.arn }
output "log_bucket" { value = aws_s3_bucket.logs.id }
