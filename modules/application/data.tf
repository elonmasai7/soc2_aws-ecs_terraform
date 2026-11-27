data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

data "aws_region" "current" {}

data "aws_elb_service_account" "this" {}

data "aws_route53_zone" "this" {
  name         = var.hosted_zone_name
  private_zone = false
}
