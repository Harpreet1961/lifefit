### main.tf variable
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}
#### VPC module variables
variable "vpc_enabled" {
  description = "Enable VPC module"
  type        = bool
  default     = true
}

variable "tfc_vpc_object" {
  description = "VPC object values"
  type = map(object({
    vpc_name    = string
    vpc_cidr    = string
    igw_enabled = bool
    enable_dns_support = bool
    enable_dns_hostnames = bool

  }))

}

variable "tfc_subnet_object" {
  description = "Subnet object values"
  type = map(object({
    subnet_name             = string
    subnet_cidr             = string
    map_public_ip_on_launch = bool
    vpc_key                 = string
    availability_zone       = string
    subnet_type             = string
  }))

}
variable "nat_gateway_strategies" {
  description = "Strategies for NAT gateway deployment"
  type        = string
 # default     = "single" # Options: "single" or "multiple"
  validation {
    condition     = contains(["single", "multiple"], var.nat_gateway_strategies)
    error_message = "Invalid NAT gateway strategy. Allowed values are 'single' or 'multiple'."
  }
}
