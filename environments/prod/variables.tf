variable "region" {
  description = "AWS region."
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "name" {
  description = "Short prefix applied to every resource."
  type        = string
  default     = "acme"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,11}$", var.name))
    error_message = "name must be 2-12 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "owner_email" {
  description = "Owning team's email, applied as the Owner tag."
  type        = string
}

variable "alert_email" {
  description = "Recipient of security and availability alerts."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "single_nat_gateway" {
  description = "Share one NAT gateway across availability zones to reduce cost."
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "Fully qualified domain name of the application."
  type        = string
}

variable "hosted_zone_name" {
  description = "Existing public Route 53 hosted zone containing domain_name."
  type        = string
}

variable "container" {
  description = "Container runtime settings."
  type = object({
    port              = optional(number, 8080)
    health_check_path = optional(string, "/healthz")
    cpu               = optional(number, 512)
    memory            = optional(number, 1024)
    cpu_architecture  = optional(string, "X86_64")
    initial_image_tag = optional(string, "bootstrap")
  })
  default = {}
}

variable "github" {
  description = "GitHub organization and repositories allowed to deploy."
  type = object({
    organization           = string
    infra_repository       = string
    application_repository = string
  })
}

variable "state_bucket_name" {
  description = "Terraform state bucket, from the bootstrap output."
  type        = string
}

variable "state_kms_key_arn" {
  description = "KMS key of the state bucket, from the bootstrap output."
  type        = string
}

variable "vanta_external_id" {
  description = "External ID from Vanta > Connections > AWS."
  type        = string
  sensitive   = true
}
