module "network" {
  source = "../../modules/network"

  name               = local.name
  vpc_cidr           = var.vpc_cidr
  logs_kms_key_arn   = module.security_baseline.logs_kms_key_arn
  single_nat_gateway = var.single_nat_gateway
}
