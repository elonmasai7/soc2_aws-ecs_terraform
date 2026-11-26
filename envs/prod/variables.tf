variable "region" { default = "eu-west-1" }
variable "environment" { default = "prod" }
variable "name" {
  description = "Short prefix for all resources (lowercase, <= 12 chars)"
  default     = "acme"
}
variable "owner_email" { description = "Team/owner email tag for asset ownership" }
variable "alert_email" { description = "Where security and availability alerts go" }
variable "vpc_cidr" { default = "10.20.0.0/16" }
variable "single_nat_gateway" { default = false }

variable "domain_name" { description = "App FQDN, e.g. app.example.com" }
variable "hosted_zone_name" { description = "Existing public Route53 zone, e.g. example.com" }
variable "container_port" { default = 8080 }
variable "health_check_path" { default = "/healthz" }
variable "cpu_architecture" { default = "X86_64" }

variable "github_org" {}
variable "infra_repo" { description = "This repository's name" }
variable "app_repo" { description = "Application repository's name" }
variable "state_bucket_name" { description = "From bootstrap output state_bucket" }
variable "state_kms_key_arn" { description = "From bootstrap output state_kms_key_arn" }

variable "vanta_external_id" {
  description = "External ID shown in Vanta > Connections > AWS"
  sensitive   = true
}
