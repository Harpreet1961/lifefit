locals {
  eks_object = {
    "lifefit-eks1" = {
      cluster_name = "lifefit-eks1"
      addons= [
        
            { addon_name = "vpc-cni",    addon_version = "v1" },
        { addon_name = "kube-proxy", addon_version = "v2" },
        { addon_name = "coredns",    addon_version = "v3" }
        
      ]
    }
  }
}

