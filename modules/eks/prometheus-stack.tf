
resource "helm_release" "prometheus-helm" {
  name             = "prometheus"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = "81.0.0"
  namespace        = "observability"
  create_namespace = true
  cleanup_on_fail  = true
  recreate_pods    = true
  replace          = true

  timeout = 2000

  set {
    name  = "grafana.service.type"
    value = "ClusterIP"
  }

  set {
    name  = "grafana.ingress.enabled"
    value = "false"
  }

  # Serve Grafana under /grafana
  set {
     name  = "grafana.grafana\\.ini.server.root_url"
     value = "%(protocol)s://%(domain)s/grafana/"
  }

  set {
    name  = "grafana.grafana\\.ini.server.serve_from_sub_path"
    value = "true"
  }

  set {
      name  = "grafana.grafana\\.ini.server.domain"
      value = "%(domain)s"
  }

  set {
    name  = "prometheus.service.type"
    value = "ClusterIP"
  }
}



 