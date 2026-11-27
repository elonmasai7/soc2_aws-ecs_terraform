variable "name" {
  description = "Globally unique bucket name."
  type        = string
}

variable "kms_key_arn" {
  description = "Customer-managed KMS key for default encryption. Null selects SSE-S3."
  type        = string
  default     = null
}

variable "policy_documents" {
  description = "Additional bucket policy documents (JSON) merged with the TLS-only statement."
  type        = list(string)
  default     = []
}

variable "noncurrent_version_retention_days" {
  description = "Days before noncurrent object versions are deleted."
  type        = number
  default     = 90
}

variable "archive_after_days" {
  description = "Days before current objects move to Glacier. Null disables archiving."
  type        = number
  default     = null
}

variable "expire_after_days" {
  description = "Days before current objects expire. Null disables expiry."
  type        = number
  default     = null
}

variable "force_destroy" {
  description = "Allow Terraform to delete the bucket while it still holds objects."
  type        = bool
  default     = false
}
