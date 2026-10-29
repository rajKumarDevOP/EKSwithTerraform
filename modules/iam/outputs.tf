output "eks_cluster_role_arn" {
  value = aws_iam_role.eks-cluster-role.arn
}

output "eks_nodegroup_role_arn" {
  value = aws_iam_role.eks-nodegroup-role.arn 
}

output "eks_bastion_iam_instance_profile_name" {
  value = aws_iam_instance_profile.eks-bastionhost-profile.name
}

output "eks_bastion_role_arn" {
  value = aws_iam_role.eks-bastionhost-role.arn
}

output "eks_alb_controller_role_arn" {
  value = aws_iam_role.eks_alb_controller_role.arn 
}
