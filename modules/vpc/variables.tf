variable "env" {
  description = "Environment name"
  type        = string
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet" {
  description = "List of CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_subnet" {
  description = "List of CIDR blocks for private subnets"
  type        = list(string)
}

variable "availability_zone" {
  description = "List of availability zones"
  type        = list(string)
}

variable "bastion_allowed_ssh_ips" {
  description = "List of allowed public IP CIDRs for SSH access"
  type        = list(string)

}