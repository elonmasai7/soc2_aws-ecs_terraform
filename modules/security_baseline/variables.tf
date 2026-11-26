variable "name" {}
variable "alert_email" {
  description = "Security alert recipient (SNS email subscription must be confirmed by clicking the link)"
  default     = ""
}
variable "log_retention_days" { default = 365 }
