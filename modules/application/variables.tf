variable "name" {
  description = "Name prefix for all resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC hosting the service."
  type        = string
}

variable "public_subnet_ids" {
  description = "Subnets for the load balancer."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Subnets for the ECS tasks."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group attached to the load balancer."
  type        = string
}

variable "task_security_group_id" {
  description = "Security group attached to the ECS tasks."
  type        = string
}

variable "domain_name" {
  description = "Fully qualified domain name served by the load balancer."
  type        = string
}

variable "hosted_zone_name" {
  description = "Existing public Route 53 hosted zone containing domain_name."
  type        = string
}

variable "logs_kms_key_arn" {
  description = "KMS key encrypting application log groups."
  type        = string
}

variable "alarm_topic_arn" {
  description = "SNS topic notified by availability alarms."
  type        = string
}

variable "database" {
  description = "Connection details injected into the container."
  type = object({
    host        = string
    port        = number
    name        = string
    secret_arn  = string
    kms_key_arn = string
  })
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

  validation {
    condition     = contains(["X86_64", "ARM64"], var.container.cpu_architecture)
    error_message = "cpu_architecture must be X86_64 or ARM64."
  }
}

variable "scaling" {
  description = "Service scaling limits and target."
  type = object({
    desired_count      = optional(number, 2)
    min_tasks          = optional(number, 2)
    max_tasks          = optional(number, 10)
    cpu_target_percent = optional(number, 60)
  })
  default = {}
}

variable "waf_rate_limit" {
  description = "Requests per five minutes per IP address before WAF blocks."
  type        = number
  default     = 1000
}

variable "log_retention_days" {
  description = "Retention of application log groups."
  type        = number
  default     = 365
}
