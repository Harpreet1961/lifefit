locals {
  eks_object = {for k, v in var.tfc_eks_object : k => v}
}

resource "aws_eks_cluster" "eks_cluster" {
  for_each = local.eks_object
  name     = each.value.cluster_name
  version  = each.value.cluster_version
  bootstrap_self_managed_addons = each.value.bootstrap_self_managed_addons
  role_arn = aws_iam_role.cluster_role[each.key].arn
  access_config {
    authentication_mode = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }
  

  vpc_config {
    subnet_ids  = var.subnet_ids[each.value.vpc_key]
    endpoint_private_access = each.value.endpoint_private_access
    endpoint_public_access  = each.value.endpoint_public_access 
    public_access_cidrs     = each.value.public_access_cidrs
    #security_group_ids = each.value.security_group_ids
  }

  tags = {
    Name = each.value.cluster_name
  }
  depends_on = [aws_iam_role_policy_attachment.cluster_role_policy_attachment]
}


resource "aws_iam_role" "cluster_role" {
  for_each = local.eks_object
  name     = "${each.value.cluster_name}-eks-cluster-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })
  
}

resource "aws_iam_role_policy_attachment" "cluster_role_policy_attachment" {
  for_each = local.eks_object
  role     = aws_iam_role.cluster_role[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

###### Node Group Resources#####
resource "aws_eks_node_group" "eks_node_group" {
  for_each = local.eks_object
  cluster_name    = aws_eks_cluster.eks_cluster[each.key].name
  node_group_name = "${each.value.cluster_name}-node-group"
  node_role_arn   = aws_iam_role.node_group_role[each.key].arn
  subnet_ids      = var.subnet_ids[each.value.vpc_key]
  scaling_config {
    desired_size = each.value.node_group_desired_capacity
    max_size     = each.value.node_group_max_size
    min_size     = each.value.node_group_min_size
  }
  instance_types = each.value.node_group_instance_types
  tags = {
    Name = "${each.value.cluster_name}-node-group"
  }
  depends_on = [aws_iam_role_policy_attachment.node_group_role_policy_attachment, aws_iam_role_policy_attachment.node_group_cni_policy_attachment, aws_iam_role_policy_attachment.node_group_registry_policy_attachment]
  
}

resource "aws_iam_role" "node_group_role" {
  for_each = local.eks_object
  name     = "${each.value.cluster_name}-eks-node-group-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}
resource "aws_iam_role_policy_attachment" "node_group_role_policy_attachment" {
  for_each = local.eks_object
  role     = aws_iam_role.node_group_role[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}
resource "aws_iam_role_policy_attachment" "node_group_cni_policy_attachment" {
  for_each = local.eks_object
  role     = aws_iam_role.node_group_role[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}
resource "aws_iam_role_policy_attachment" "node_group_registry_policy_attachment" {
  for_each = local.eks_object
  role     = aws_iam_role.node_group_role[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}


########Fargate Profile Resources#####
resource "aws_eks_fargate_profile" "fargate_profile" {
  for_each = local.eks_object
  cluster_name = aws_eks_cluster.eks_cluster[each.key].name
  fargate_profile_name = "${each.value.cluster_name}-fargate-profile"
  pod_execution_role_arn = aws_iam_role.fargate_pod_execution_role[each.key].arn
  subnet_ids = var.subnet_ids[each.value.vpc_key]
  selector {
    namespace = "lifefit"
  }
  tags = {
    Name = "${each.value.cluster_name}-fargate-profile"
  }
  depends_on = [aws_iam_role_policy_attachment.fargate_pod_execution_role_policy_attachment]
}

resource "aws_iam_role" "fargate_pod_execution_role" {
  for_each = local.eks_object
  name     = "${each.value.cluster_name}-fargate-pod-execution-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks-fargate-pods.amazonaws.com"
        }
      }
    ]
  })
}
resource "aws_iam_role_policy_attachment" "fargate_pod_execution_role_policy_attachment" {
  for_each = local.eks_object
  role     = aws_iam_role.fargate_pod_execution_role[each.key].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
}

####### ADD ONS RESOURCES ######
resource "aws_eks_addon" "addon" {
  for_each = merge ([ 
    for k, v in local.eks_object : { 
        for i, addon in v.addons : "${k}-${i}" => { 
            cluster_key = k, addon_name = addon.addon_name, addon_version = addon.addon_version } } ]...)
  cluster_name = aws_eks_cluster.eks_cluster[each.value.cluster_key].name
  addon_name   = each.value.addon_name
  addon_version =  each.value.addon_version
  resolve_conflicts_on_create = "OVERWRITE"  
  resolve_conflicts_on_update = "PRESERVE"
  #service_account_role_arn = each.value.service_account_role_arn
  depends_on = [aws_eks_node_group.eks_node_group, aws_eks_fargate_profile.fargate_profile]
}