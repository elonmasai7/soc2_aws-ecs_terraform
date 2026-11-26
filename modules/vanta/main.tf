# Cross-account read-only role Vanta assumes to scan the account.
# Confirm the trust account ID and any extra policy against
# Vanta > Connections > AWS (it also shows your unique External ID).
variable "external_id" { sensitive = true }
variable "vanta_account_id" { default = "956993596390" }

data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.vanta_account_id}:root"]
    }
    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = [var.external_id]
    }
  }
}
resource "aws_iam_role" "vanta" {
  name               = "vanta-auditor"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}
resource "aws_iam_role_policy_attachment" "security_audit" {
  role       = aws_iam_role.vanta.name
  policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}
data "aws_iam_policy_document" "deny_data" {
  statement {
    effect    = "Deny"
    actions   = ["datapipeline:EvaluateExpression", "datapipeline:QueryObjects", "rds:DownloadDBLogFilePortion"]
    resources = ["*"]
  }
}
resource "aws_iam_role_policy" "deny_data" {
  role   = aws_iam_role.vanta.id
  policy = data.aws_iam_policy_document.deny_data.json
}
output "role_arn" { value = aws_iam_role.vanta.arn }
