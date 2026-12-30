provider "aws" {
  region = var.aws_region


}

module "vpc" {
  source            = "./modules/VPC"
  tfc_vpc_object    = var.tfc_vpc_object
  tfc_subnet_object = var.tfc_subnet_object
  vpc_enabled       = var.vpc_enabled
  nat_gateway_strategies = var.nat_gateway_strategies

}

module "eks" {
  source          = "./modules/EKS"
  tfc_eks_object  = var.tfc_eks_object
  subnet_ids      = module.vpc.private_subnet_by_vpc
  depends_on      = [module.vpc]
}
