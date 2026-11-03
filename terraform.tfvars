env            = "dev"
region         = "ap-south-1"
vpc_cidr_block = "10.10.0.0/16"

public_subnet  = ["10.10.1.0/24", "10.10.2.0/24"]
private_subnet = ["10.10.4.0/24", "10.10.5.0/24"]
availability_zone = ["ap-south-1a", "ap-south-1c"]
bastion_allowed_ssh_ips= [
  "103.207.59.158/32",
  "103.208.226.238/32",
  "38.183.104.10/32",
  "202.134.191.30/32"
]

# EKS
cluster_version         = "1.36"
cluster_name            = "EKS-cluster"
endpoint_private_access = true
endpoint_public_access  = true
authentication_mode     = "API_AND_CONFIG_MAP"

ondemand_instance_types = ["t3a.medium"]
spot_instance_types     = ["t3a.large", "t3a.xlarge", "t3a.medium"]

desired_capacity_on_demand = "1"
min_capacity_on_demand     = "1"
max_capacity_on_demand     = "2"

desired_capacity_spot = "1"
min_capacity_spot     = "1"
max_capacity_spot     = "2"

addons = [
  {
    name    = "vpc-cni",
    version = "v1.22.4-eksbuild.10"
  },
  {
    name    = "coredns"
    version = "v1.14.7-eksbuild.22"
  },
  {
    name    = "kube-proxy"
    version = "v1.36.0-eksbuild.58"
  },
  {
    name    = "aws-efs-csi-driver"
    version = "v3.5.3-eksbuild.1"
  },
  {
    name    = "aws-ebs-csi-driver"
    version = "v1.67.2-eksbuild.1"
  }

]



#BASTION
bastion_image_id      = "ami-02b8269d5e85954ef" # change this to your own ami id ubuntu machine
bastion_instance_type = "t2.micro"
bastion_tags          = { Name = "bastionhost" }
bastion_key_name      = "eks-bastion" # create your own key pair

tags = {
  Project     = "vpc-alb"
  Environment = "dev"
}
