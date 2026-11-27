data "aws_iam_policy_document" "access_logs_delivery" {
  statement {
    sid       = "LoadBalancerWritesLogs"
    actions   = ["s3:PutObject"]
    resources = ["${local.access_logs_bucket_arn}/AWSLogs/${local.account_id}/*"]

    principals {
      type        = "AWS"
      identifiers = [data.aws_elb_service_account.this.arn]
    }
  }
}

module "access_logs_bucket" {
  source = "../secure_bucket"

  name              = local.access_logs_bucket_name
  policy_documents  = [data.aws_iam_policy_document.access_logs_delivery.json]
  expire_after_days = 400

  noncurrent_version_retention_days = 30
}
