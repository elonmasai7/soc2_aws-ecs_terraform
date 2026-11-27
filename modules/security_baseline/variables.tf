variable "name" {
  description = "Name prefix for all resources."
  type        = string
}

variable "alert_email" {
  description = "Recipient of security alerts. The SNS subscription must be confirmed from the inbox."
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "Retention of CloudWatch log groups."
  type        = number
  default     = 365
}

variable "audit_archive_after_days" {
  description = "Days before audit logs move to Glacier."
  type        = number
  default     = 90
}

variable "audit_expire_after_days" {
  description = "Days before audit logs expire."
  type        = number
  default     = 2555
}
