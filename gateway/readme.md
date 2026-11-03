kubectl apply --server-side -f \
https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.6.0/standard-install.yaml
kubectl apply -f \
https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v2.17.0/config/crd/gateway/gateway-crds.yaml

kubectl create namespace gateway-system