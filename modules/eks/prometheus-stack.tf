
# #kube-prometheus-stack collects Kubernetes manifests, Grafana dashboards, 
# #and Prometheus rules combined with documentation and scripts to provide easy to operate end-to-end Kubernetes cluster monitoring with Prometheus using the Prometheus Operator.
# resource "helm_release" "prometheus-helm" {
#   name             = "prometheus"
#   repository       = "https://prometheus-community.github.io/helm-charts"
#   chart            = "kube-prometheus-stack"
#   version          = "81.0.0"
#   namespace        = "prometheus"
#   create_namespace = true
#   cleanup_on_fail  = true
#   recreate_pods    = true
#   replace          = true

#   timeout = 2000

#   set {
#     name  = "podSecurityPolicy.enabled"
#     value = true
#   }

#   set {
#     name  = "server.persistentVolume.enabled"
#     value = true
#   }

#   set {
#     name  = "grafana.service.type"
#     value = "ClusterIP" #LoadBalancer #ClusterIP #NodePort
#   }

 

#   set {
#     name  = "prometheus.service.type"
#     value = "ClusterIP" #LoadBalancer #ClusterIP #NodePort
#   }

   
# }

# data "kubernetes_service_v1" "prometheus_server" {
#   metadata {
#     name      = "prometheus-kube-prometheus-prometheus"
#     namespace = "prometheus"
#   }
# }

# data "kubernetes_service_v1" "grafana_server" {
#   metadata {
#     name      = "prometheus-grafana"
#     namespace = "prometheus"
#   }
# }
