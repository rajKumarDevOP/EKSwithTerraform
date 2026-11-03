output "cluster_endpoint" {
  value =  aws_eks_cluster.eks.endpoint
}

output "cluster_name" {
  value =  aws_eks_cluster.eks.name  
}

output "oidc_provider_url" {
  value = aws_iam_openid_connect_provider.eks-oidc.url
}

output "oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.eks-oidc.arn
}

output "cluster_certificate_authority_data" {
  value = aws_eks_cluster.eks.certificate_authority[0].data  
}
# output "argocd_url" {
#   value = try(data.kubernetes_service_v1.argocd_server.status[0].load_balancer[0].ingress[0].hostname, "")
# }


# output "prometheus_url" {
#   value = try(data.kubernetes_service_v1.prometheus_server.status[0].load_balancer[0].ingress[0].hostname, "")
# }

# output "grafana_url" {
#   value = try(data.kubernetes_service_v1.grafana_server.status[0].load_balancer[0].ingress[0].hostname, "")
# }
