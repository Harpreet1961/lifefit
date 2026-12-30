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
variable "tfc_eks_object" {
  description = "EKS object values"
  type = map(object({
    cluster_name           = string
    cluster_version        = string
    bootstrap_self_managed_addons = bool
    endpoint_private_access = bool
    endpoint_public_access  = bool
    public_access_cidrs     = list(string)
   # cluster_endpoint       = string
   # cluster_certificate    = string
   # cluster_role_arn       = string
    vpc_key                = string
   # subnet_keys            = list(string)
   # security_group_ids     = list(string)
   # node_group_name        = string
   # node_group_instance_type = string
    node_group_desired_capacity = number
    node_group_min_size    = number
    node_group_max_size    = number
    node_group_instance_types         = list(string)
    addons = optional(list(object({
      addon_name    = string
      addon_version = string
     # service_account_role_arn = optional(string)
    })), [])
  }))
  
} 
