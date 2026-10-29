resource "aws_iam_role" "eks-cluster-role" {
 
  name  = "${var.cluster_name}-cluster_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "eks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
  
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEKSClusterPolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks-cluster-role.name
}

resource "aws_iam_role" "eks-nodegroup-role" {
    name  = "${var.cluster_name}-nodegroup_role"
    
    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
            Service = "ec2.amazonaws.com"
        }
        }]
    })
}

resource "aws_iam_role_policy_attachment" "eks-AmazonWorkerNodePolicy" {
    policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
    role       = aws_iam_role.eks-nodegroup-role.name
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEKS_CNI_Policy" {
    policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
    role       = aws_iam_role.eks-nodegroup-role.name
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEC2ContainerRegistryReadOnly" {
    policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
    role       = aws_iam_role.eks-nodegroup-role.name
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEBSCSIDriverPolicy" {
    policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
    role       = aws_iam_role.eks-nodegroup-role.name
}


data "aws_iam_policy_document" "eks_oidc_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"
    condition {
      test   = "StringEquals"
      variable = "${replace(var.eks_oidc_provider_url, "https://", "")}:sub"
      values = ["system:serviceaccount:default:aws-demo"]
    }
    condition {
      test     = "StringEquals"
      variable = "${replace(var.eks_oidc_provider_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
    principals {
      identifiers = [var.eks_oidc_provider_arn]
      type        = "Federated"
    }
  }
}

resource "aws_iam_role" "eks_oidc_role" {
   name = "${var.cluster_name}-oidc_role"
   assume_role_policy = data.aws_iam_policy_document.eks_oidc_assume_role_policy.json

}

resource "aws_iam_policy" "eks_oidc_policy" {
  name = "${var.cluster_name}-oidc_policy"
  policy = jsonencode({
    statement = [{
      Action = [
        "s3:GetObject",
        "s3:ListBucket"
      ]
      Effect = "Allow"
      Resource = [
        "arn:aws:s3:::eks-bucket",
        "arn:aws:s3:::eks-bucket/*"
      ]
    }]
    Version = "2012-10-17"
  })

}



resource "aws_iam_role_policy_attachment" "eks-oidc-policy-attachment" {
  policy_arn = aws_iam_policy.eks_oidc_policy.arn
  role       = aws_iam_role.eks_oidc_role.name
}

resource "aws_iam_role" "eks-bastionhost-role" {
  name  = "${var.cluster_name}-bastionhost_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
              }
      Action = "sts:AssumeRole"
    }]
  })
}


resource "aws_iam_policy" "eks-bastionhost_policy" {
  name= "${var.cluster_name}-bastionhost_policy"
  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "FullEKSAccess"
        Effect   = "Allow"
        Action   = ["eks:*"]
        Resource = "*"
      },
      {
        Sid      = "FullEC2Access"
        Effect   = "Allow"
        Action   = ["ec2:*"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eks-bastionhost-policy-attachment" {
  policy_arn = aws_iam_policy.eks-bastionhost_policy.arn
  role       = aws_iam_role.eks-bastionhost-role.name
}

resource "aws_iam_instance_profile" "eks-bastionhost-profile" {
  name = "${var.cluster_name}-bastionhost_profile"
  role = aws_iam_role.eks-bastionhost-role.name
}