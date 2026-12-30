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
      #service_account_role_arn = optional(string)
    })), [])
    
  }))
  
}

variable "subnet_ids" {
  description = "List of subnet IDs for EKS cluster"
  type        = map(list(string))
}