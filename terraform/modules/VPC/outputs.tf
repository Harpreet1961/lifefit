output "vpc_id" {
  value = { for k, v in aws_vpc.vpc : k => v.id if var.vpc_enabled == true }

}

output "public_subnet_id" {
  value = { for k, v in aws_subnet.public_subnet : k => v.id if var.vpc_enabled == true }

}

output "private_subnet_id" {
  value = { for k, v in aws_subnet.private_subnet : k => v.id if var.vpc_enabled == true }

}