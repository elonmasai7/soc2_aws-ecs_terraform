resource "aws_securityhub_account" "this" {
  enable_default_standards = false

  depends_on = [aws_config_configuration_recorder_status.this]
}

resource "aws_securityhub_standards_subscription" "this" {
  for_each = local.security_standards

  standards_arn = each.value

  depends_on = [aws_securityhub_account.this]
}
