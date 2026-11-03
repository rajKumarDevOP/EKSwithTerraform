
#!/bin/bash
set -Eeuo pipefail

############################################
# Logging and error handling
############################################

exec > >(tee -a /var/log/bastion-init.log) 2>&1

trap 'echo "ERROR: Command failed at line $LINENO: $BASH_COMMAND"' ERR

echo "=========================================="
echo "Starting Bastion initialization"
echo "=========================================="

############################################
# Configuration
############################################

CLUSTER_NAME="EKS-cluster"
AWS_REGION="ap-south-1"

# Match the EKS cluster Kubernetes version
K8S_VERSION="v1.36.2"

# Gateway API versions
GATEWAY_API_VERSION="v1.6.0"
LBC_VERSION="v2.17.0"

HELM_VERSION="v3.17.3"

############################################
# Architecture detection
############################################

ARCH=$(uname -m)

if [ "$ARCH" = "x86_64" ]; then
    AWS_ARCH="x86_64"
    TOOL_ARCH="amd64"
elif [ "$ARCH" = "aarch64" ]; then
    AWS_ARCH="aarch64"
    TOOL_ARCH="arm64"
else
    echo "Unsupported architecture: $ARCH"
    exit 1
fi

############################################
# 1. Install dependencies
############################################

echo "Installing dependencies"

apt-get update -y

apt-get install -y \
    curl \
    unzip \
    jq \
    tar \
    gzip \
    ca-certificates

############################################
# 2. Install AWS CLI v2
############################################

echo "Installing AWS CLI v2"

curl -fsSL \
    "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" \
    -o /tmp/awscliv2.zip

unzip -q /tmp/awscliv2.zip -d /tmp

/tmp/aws/install --update

aws --version

############################################
# 3. Install kubectl
############################################

echo "Installing kubectl ${K8S_VERSION}"

curl -fsSL \
    "https://dl.k8s.io/release/${K8S_VERSION}/bin/linux/${TOOL_ARCH}/kubectl" \
    -o /usr/local/bin/kubectl

chmod 0755 /usr/local/bin/kubectl

kubectl version --client

############################################
# 4. Install Helm
############################################

echo "Installing Helm ${HELM_VERSION}"

curl -fsSL \
    "https://get.helm.sh/helm-${HELM_VERSION}-linux-${TOOL_ARCH}.tar.gz" \
    -o /tmp/helm.tar.gz

tar -xzf /tmp/helm.tar.gz -C /tmp

install -m 0755 \
    "/tmp/linux-${TOOL_ARCH}/helm" \
    /usr/local/bin/helm

helm version

############################################
# 5. Install eksctl
############################################

echo "Installing eksctl"

curl -fsSL \
    "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_${TOOL_ARCH}.tar.gz" \
    -o /tmp/eksctl.tar.gz

tar -xzf /tmp/eksctl.tar.gz -C /tmp

install -m 0755 \
    /tmp/eksctl \
    /usr/local/bin/eksctl

eksctl version

############################################
# 6. Verify AWS identity
############################################

echo "Checking AWS identity"

aws sts get-caller-identity

############################################
# 7. Wait for EKS cluster
############################################

echo "Waiting for EKS cluster to become ACTIVE"

aws eks wait cluster-active \
    --name "$CLUSTER_NAME" \
    --region "$AWS_REGION"

echo "EKS cluster is ACTIVE"

############################################
# 8. Configure kubeconfig
############################################

echo "Configuring kubeconfig"

mkdir -p /home/ubuntu/.kube

aws eks update-kubeconfig \
    --region "$AWS_REGION" \
    --name "$CLUSTER_NAME" \
    --kubeconfig /home/ubuntu/.kube/config

chown -R ubuntu:ubuntu /home/ubuntu/.kube

chmod 700 /home/ubuntu/.kube

chmod 600 /home/ubuntu/.kube/config

export KUBECONFIG=/home/ubuntu/.kube/config

############################################
# 9. Wait for Kubernetes API
############################################

echo "Waiting for Kubernetes API access"

API_READY=false

for i in $(seq 1 60); do

    if kubectl get nodes; then
        API_READY=true
        echo "Kubernetes API is accessible"
        break
    fi

    echo "Waiting for Kubernetes API... Attempt ${i}/60"

    sleep 10

done

if [ "$API_READY" != "true" ]; then
    echo "ERROR: Kubernetes API is not accessible"
    exit 1
fi

############################################
# 10. Install Standard Gateway API CRDs
############################################

echo "Installing Standard Gateway API CRDs"

kubectl apply --server-side=true -f \
    "https://github.com/kubernetes-sigs/gateway-api/releases/download/${GATEWAY_API_VERSION}/standard-install.yaml"

echo "Waiting for Standard Gateway API CRDs"

for crd in \
    gatewayclasses.gateway.networking.k8s.io \
    gateways.gateway.networking.k8s.io \
    httproutes.gateway.networking.k8s.io \
    referencegrants.gateway.networking.k8s.io
do

    kubectl wait \
        --for=condition=Established \
        --timeout=120s \
        "crd/${crd}"

done

echo "Standard Gateway API CRDs installed successfully"

############################################
# 11. Install AWS Load Balancer Controller
#     Gateway API CRDs
############################################

echo "Installing AWS Gateway API CRDs"

kubectl apply -f \
    "https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/${LBC_VERSION}/config/crd/gateway/gateway-crds.yaml"

echo "Waiting for AWS Gateway CRDs"

for crd in \
    loadbalancerconfigurations.gateway.k8s.aws \
    targetgroupconfigurations.gateway.k8s.aws \
    listenerruleconfigurations.gateway.k8s.aws
do

    kubectl wait \
        --for=condition=Established \
        --timeout=120s \
        "crd/${crd}"

done

echo "AWS Gateway CRDs installed successfully"

############################################
# 12. Verify AWS Load Balancer Controller
############################################

echo "Checking AWS Load Balancer Controller"

kubectl rollout status \
    deployment/aws-load-balancer-controller \
    -n kube-system \
    --timeout=180s

############################################
# 13. Final verification
############################################

echo "=========================================="
echo "Verifying installed tools"
echo "=========================================="

aws --version

kubectl version --client

helm version

eksctl version

echo "=========================================="
echo "Verifying Kubernetes nodes"
echo "=========================================="

kubectl get nodes

echo "=========================================="
echo "Verifying Gateway API CRDs"
echo "=========================================="

kubectl get crds | grep -E \
    'gateway.networking.k8s.io|gateway.k8s.aws'

echo "=========================================="
echo "Bastion initialization completed"
echo "=========================================="
