output "state_bucket" {
  description = "Name of the Terraform state bucket."
  value       = module.state_bucket.id
}

output "state_kms_key_arn" {
  description = "KMS key encrypting the state bucket."
  value       = module.state_key.arn
}
