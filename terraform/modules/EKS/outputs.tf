output "endpoint" {
  value = {for k, v in aws_eks_cluster.eks_cluster : k => v.endpoint}
}