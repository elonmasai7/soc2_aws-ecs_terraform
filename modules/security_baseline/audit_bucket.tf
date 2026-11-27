data "aws_iam_policy_document" "audit_bucket_service_access" {
  statement {
    sid       = "ServicesReadBucketAcl"
    actions   = ["s3:GetBucketAcl"]
    resources = [local.audit_bucket_arn]

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com", "config.amazonaws.com"]
    }
  }

  statement {
    sid       = "ServicesWriteLogs"
    actions   = ["s3:PutObject"]
    resources = ["${local.audit_bucket_arn}/AWSLogs/${local.account_id}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com", "config.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }
}

module "audit_bucket" {
  source = "../secure_bucket"

  name               = local.audit_bucket_name
  kms_key_arn        = module.logs_key.arn
  policy_documents   = [data.aws_iam_policy_document.audit_bucket_service_access.json]
  archive_after_days = var.audit_archive_after_days
  expire_after_days  = var.audit_expire_after_days

  noncurrent_version_retention_days = 365
}
