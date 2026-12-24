provider "aws" {
  region = var.aws_region


}

module "vpc" {
  source            = "./modules/VPC"
  tfc_vpc_object    = var.tfc_vpc_object
  tfc_subnet_object = var.tfc_subnet_object
  vpc_enabled       = var.vpc_enabled
}

