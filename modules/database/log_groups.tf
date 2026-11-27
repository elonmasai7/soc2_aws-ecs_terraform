resource "aws_cloudwatch_log_group" "exported" {
  for_each = local.exported_logs

  name              = "/aws/rds/instance/${local.identifier}/${each.key}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.logs_kms_key_arn
}
