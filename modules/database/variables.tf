variable "name" {
  description = "Name prefix for all resources."
  type        = string
}

variable "subnet_ids" {
  description = "Data-tier subnets for the database subnet group."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security groups attached to the instance."
  type        = list(string)
}

variable "logs_kms_key_arn" {
  description = "KMS key encrypting the database log groups."
  type        = string
}

variable "alarm_topic_arn" {
  description = "SNS topic notified by database alarms."
  type        = string
}

variable "engine_version" {
  description = "PostgreSQL major or minor version."
  type        = string
  default     = "16"
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.large"
}

variable "allocated_storage" {
  description = "Initial storage in GiB."
  type        = number
  default     = 100
}

variable "max_allocated_storage" {
  description = "Storage autoscaling ceiling in GiB."
  type        = number
  default     = 500
}

variable "database_name" {
  description = "Name of the initial database."
  type        = string
  default     = "app"
}

variable "master_username" {
  description = "Master user name. The password is generated and held in Secrets Manager."
  type        = string
  default     = "dbadmin"
}

variable "backup_retention_days" {
  description = "Automated backup retention."
  type        = number
  default     = 35
}

variable "log_retention_days" {
  description = "Retention of database log groups."
  type        = number
  default     = 365
}

variable "low_storage_threshold_bytes" {
  description = "Free storage below which the storage alarm fires."
  type        = number
  default     = 10737418240
}
