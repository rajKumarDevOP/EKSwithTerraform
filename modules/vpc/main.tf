resource "aws_vpc" "eks_vpc" {
    cidr_block           = var.vpc_cidr_block
    enable_dns_support   = true
    enable_dns_hostnames = true
    
    tags = {
        Name = "vpc-${var.env}-${terraform.workspace}"
        ManagedBy = "Terraform"
    }

}

resource "aws_subnet" "eks_public_subnet" {  
    count                   = length(var.public_subnet)
    vpc_id                  = aws_vpc.eks_vpc.id
    cidr_block              = var.public_subnet[count.index]
    map_public_ip_on_launch = true
    availability_zone       =  var.availability_zone[count.index]

    tags = {
        Name                                        = "public-${var.env}-${count.index + 1}"
        Env                                         = var.env
        "kubernetes.io/cluster/${var.cluster_name}" = "owned"
        "kubernetes.io/role/elb"                    = "1" # For internet facing ALB
    }

    depends_on = [aws_vpc.eks_vpc]
}
resource "aws_subnet" "eks_private_subnet" {
    count = length(var.private_subnet)
    vpc_id = aws_vpc.eks_vpc.id
    cidr_block = var.private_subnet[count.index]
    availability_zone = var.availability_zone[count.index]
    map_public_ip_on_launch = false
    tags = {
        Name = "private-${var.env}-${count.index + 1}"
        Env = var.env
        "kubernetes.io/cluster/${var.cluster_name}" = "owned"
        "kubernetes.io/role/internal-elb" = "1" # For internal facing ALB
    }
    depends_on = [aws_vpc.eks_vpc]
}

resource "aws_internet_gateway" "eks_igw" {
    vpc_id = aws_vpc.eks_vpc.id
    tags = {
        Name = "eks-igw-${var.env}"
        Env = var.env
        "kubernetes.io/cluster/${var.cluster_name}" = "owned"

    }
    depends_on = [aws_vpc.eks_vpc]
}

resource "aws_eip" "eks_nat_eip" {
    domain = "vpc"
    tags = {
        Name = "eks-nat-eip-${var.env}"
        Env = var.env
        "kubernetes.io/cluster/${var.cluster_name}" = "owned"
    }
    depends_on = [aws_vpc.eks_vpc]
}

resource "aws_nat_gateway" "eks_nat_gw" {
  subnet_id = aws_subnet.eks_public_subnet[0].id
  allocation_id = aws_eip.eks_nat_eip.id
  tags = {
    Name = "eks-nat-gw-${var.env}"
    Env = var.env
    "kubernetes.io/cluster/${var.cluster_name}" = "owned"
  }
}

resource "aws_route_table" "eks_public_rt" {
    vpc_id = aws_vpc.eks_vpc.id
    route{
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.eks_igw.id
    }

    tags ={
        Name = "eks-public-rt-${var.env}"
        Env = var.env
        "kubernetes.io/cluster/${var.cluster_name}" = "owned"
    }
    depends_on = [aws_vpc.eks_vpc, aws_internet_gateway.eks_igw]
}

resource "aws_route_table_association" "eks_public_rt_association" {
    count = length(var.public_subnet)
    subnet_id = aws_subnet.eks_public_subnet[count.index].id
    route_table_id = aws_route_table.eks_public_rt.id
    depends_on = [aws_route_table.eks_public_rt, aws_subnet.eks_public_subnet]
}

resource "aws_route_table" "eks_private_rt" {
    vpc_id = aws_vpc.eks_vpc.id
    route{
        cidr_block = "0.0.0.0/0"
        nat_gateway_id = aws_nat_gateway.eks_nat_gw.id
    }
    tags ={
        Name = "eks-private-rt-${var.env}"
        Env = var.env
        "kubernetes.io/cluster/${var.cluster_name}" = "owned"
    }
    depends_on = [aws_vpc.eks_vpc, aws_nat_gateway.eks_nat_gw]
}

resource "aws_route_table_association" "eks_private_rt_association" {
    count = length(var.private_subnet)
    subnet_id = aws_subnet.eks_private_subnet[count.index].id
    route_table_id = aws_route_table.eks_private_rt.id
    depends_on = [aws_route_table.eks_private_rt, aws_subnet.eks_private_subnet]
}

resource "aws_security_group" "eks-cluster-sg" {
  name        = "eks-cluster-sg-${terraform.workspace}"
  description = "Allow 443 from Jump Server only"

  vpc_id = aws_vpc.eks_vpc.id

  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion-sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "eks-cluster-sg-${terraform.workspace}"
  }
}

resource "aws_security_group" "bastion-sg" {
  name        = "bastion-sg-${terraform.workspace}"
  description = "Allow SSH to Bastion"
  vpc_id      = aws_vpc.eks_vpc.id

  dynamic "ingress" {
    for_each = var.bastion_allowed_ssh_ips

    content {
      description = "SSH from ${ingress.value}"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bastion-sg-${terraform.workspace}"
  }
}
