# resource "kubernetes_service_account" "alb_controller_sa" {
#   metadata {
#     name      = "aws-load-balancer-controller"
#     namespace = "kube-system"
#     annotations = {
#       "eks.amazonaws.com/role-arn" = var.eks_alb_controller_role_arn
#     }
#   }
#   depends_on = [aws_eks_cluster.eks, aws_eks_node_group.eks-ondemand-node]
# }
