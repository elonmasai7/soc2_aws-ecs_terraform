resource "aws_cloudwatch_event_rule" "findings" {
  for_each = local.finding_rules

  name          = "${var.name}-${each.key}"
  event_pattern = jsonencode(each.value)
}

resource "aws_cloudwatch_event_target" "findings" {
  for_each = local.finding_rules

  rule = aws_cloudwatch_event_rule.findings[each.key].name
  arn  = aws_sns_topic.alerts.arn
}
