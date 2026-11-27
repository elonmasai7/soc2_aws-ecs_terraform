output "vpc_id" {
  description = "VPC identifier."
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "VPC CIDR block."
  value       = aws_vpc.this.cidr_block
}

output "subnet_ids" {
  description = "Subnet IDs keyed by tier (public, private, data), ordered by availability zone."
  value = {
    for tier, subnets in local.subnets_by_tier :
    tier => [for key in sort(keys(subnets)) : aws_subnet.this[key].id]
  }
}
