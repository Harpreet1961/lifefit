output "vpc_id" {
  value = module.vpc.vpc_id

}

output "public_subnet_id" {
  value = module.vpc.public_subnet_id


}
output "private_subnet_id" {
  value = module.vpc.private_subnet_id

}

output "private_subnet_by_vpc" {
  value = module.vpc.private_subnet_by_vpc

}

output "public_subnet_by_vpc" {
  value = module.vpc.public_subnet_by_vpc

}

output "eks_endpoint" {
  value = module.eks.endpoint

}