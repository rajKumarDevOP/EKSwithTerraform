#!/bin/bash
 

############################################
# Install AWS CLI v2
############################################

# Download AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"

# Unzip

sudo apt update
sudo apt install -y curl unzip

unzip awscliv2.zip
sudo ./aws/install

# Verify
aws --version

############################################
# Install kubectl (Official Kubernetes Repo)
############################################
mkdir -p /etc/apt/keyrings

curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.33/deb/Release.key \
  | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

chmod 644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] \
https://pkgs.k8s.io/core:/stable:/v1.33/deb/ /" \
| tee /etc/apt/sources.list.d/kubernetes.list

apt-get update -y
apt-get install -y kubectl

############################################
# kubectl Completion & Alias (Persistent)
############################################
# cat <<'EOF' >/etc/profile.d/kubectl.sh
# source <(kubectl completion bash)
# alias k=kubectl
# complete -F __start_kubectl k
# EOF

# chmod +x /etc/profile.d/kubectl.sh

############################################
# Install eksctl
############################################
ARCH=amd64
PLATFORM="$(uname -s)_${ARCH}"

curl -sLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_${PLATFORM}.tar.gz"

curl -sL "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_checksums.txt" \
  | grep "${PLATFORM}" | sha256sum --check -

tar -xzf eksctl_${PLATFORM}.tar.gz -C /tmp
install -m 0755 /tmp/eksctl /usr/local/bin/eksctl

rm -f eksctl_${PLATFORM}.tar.gz /tmp/eksctl

 

############################################
# Install Helm (Official Repo)
############################################
curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey \
  | gpg --dearmor -o /usr/share/keyrings/helm.gpg

chmod 644 /usr/share/keyrings/helm.gpg

echo "deb [signed-by=/usr/share/keyrings/helm.gpg] \
https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" \
| tee /etc/apt/sources.list.d/helm-stable-debian.list

sudo apt-get update -y
sudo apt-get install -y helm

 

# sudo apt update
# sudo apt install -y curl unzip
# curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
# unzip awscliv2.zip
# sudo ./aws/install
aws eks update-kubeconfig --region ap-south-1 --name EKS-cluster
kubectl apply --server-side=true -f \
    "https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.6.0/standard-install.yaml"
# kubectl apply -f \
#   https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/refs/heads/main/config/crd/gateway/gateway-crds.yaml

#  kubectl get crd | grep gateway.networking.k8s.io
#  kubectl get crd | grep gateway.k8s.aws









