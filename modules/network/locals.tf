locals {
  availability_zones = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  tier_offsets = {
    public  = 0
    private = 10
    data    = 20
  }

  subnets = merge([
    for tier, offset in local.tier_offsets : {
      for index, zone in local.availability_zones : "${tier}-${index}" => {
        tier  = tier
        index = index
        zone  = zone
        cidr  = cidrsubnet(var.vpc_cidr, 8, offset + index)
      }
    }
  ]...)

  subnets_by_tier = {
    for tier in keys(local.tier_offsets) : tier => {
      for key, subnet in local.subnets : key => subnet if subnet.tier == tier
    }
  }

  nat_gateways = var.single_nat_gateway ? { "0" = "public-0" } : {
    for index in range(var.az_count) : tostring(index) => "public-${index}"
  }
}
