module "state_key" {
  source = "../modules/kms_key"

  name        = var.state_bucket_name
  description = "Terraform state encryption"
}

module "state_bucket" {
  source = "../modules/secure_bucket"

  name        = var.state_bucket_name
  kms_key_arn = module.state_key.arn
}
