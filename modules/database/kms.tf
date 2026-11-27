module "encryption_key" {
  source = "../kms_key"

  name        = "${var.name}-database"
  description = "${var.name} database and secret encryption"
}
