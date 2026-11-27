module "security_baseline" {
  source = "../../modules/security_baseline"

  name        = local.name
  alert_email = var.alert_email
}
