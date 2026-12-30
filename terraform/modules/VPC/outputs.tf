output "vpc_id" {
  value = { for k, v in aws_vpc.vpc : k => v.id if var.vpc_enabled == true }

}

output "public_subnet_id" {
  value = { for k, v in aws_subnet.public_subnet : k => v.id if var.vpc_enabled == true }

}

output "private_subnet_id" {
  value = { for k, v in aws_subnet.private_subnet : k => v.id if var.vpc_enabled == true }

}

output "private_subnet_by_vpc" {
  value = {
    for k in keys(local.vpc_object) :  k => 
      [for sk, sv in local.private_subnet_object : aws_subnet.private_subnet[sk].id if sv.vpc_key == k]
     if var.vpc_enabled == true
  }
}

output "public_subnet_by_vpc" {
  value = {
    for k in keys(local.vpc_object) :  k => 
      [for sk, sv in local.public_subnet_object : aws_subnet.public_subnet[sk].id if sv.vpc_key == k]
     if var.vpc_enabled == true
  }
}