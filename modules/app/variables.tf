variable "name" {}
variable "vpc_id" {}
variable "public_subnet_ids" { type = list(string) }
variable "private_subnet_ids" { type = list(string) }
variable "app_sg_id" {}
variable "domain_name" { description = "FQDN served by the ALB, e.g. app.example.com" }
variable "hosted_zone_name" { description = "Existing public Route53 zone, e.g. example.com" }
variable "logs_kms_key_arn" {}
variable "alarm_topic_arn" {}
variable "db_secret_arn" {}
variable "db_kms_key_arn" {}
variable "db_host" {}
variable "db_port" {}
variable "db_name" {}

variable "container_port" { default = 8080 }
variable "health_check_path" { default = "/healthz" }
variable "cpu" { default = 512 }
variable "memory" { default = 1024 }
variable "cpu_architecture" {
  description = "X86_64 or ARM64. Your image must be built for the same one."
  default     = "X86_64"
}
variable "initial_image_tag" {
  description = "Tag for the first task definition. CI deploys every later revision."
  default     = "bootstrap"
}
variable "desired_count" { default = 2 }
variable "min_tasks" { default = 2 }
variable "max_tasks" { default = 10 }
variable "waf_rate_limit" {
  description = "Requests per 5 min per IP before WAF blocks"
  default     = 1000
}
variable "log_retention_days" { default = 365 }
