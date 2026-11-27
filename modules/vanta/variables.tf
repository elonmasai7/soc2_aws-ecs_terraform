variable "external_id" {
  description = "External ID shown under Vanta > Connections > AWS."
  type        = string
  sensitive   = true
}

variable "vanta_account_id" {
  description = "AWS account ID Vanta assumes the role from. Confirm against Vanta's AWS setup page."
  type        = string
  default     = "956993596390"
}

variable "role_name" {
  description = "Name of the auditor role."
  type        = string
  default     = "vanta-auditor"
}
