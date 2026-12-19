data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  acct = data.aws_caller_identity.current.account_id
  part = data.aws_partition.current.partition
  eks  = "arn:${local.part}:eks:${var.region}:${local.acct}"
  iam  = "arn:${local.part}:iam::${local.acct}"
  managed_policies = [
    "arn:${local.part}:iam::aws:policy/AmazonEKSClusterPolicy",
    "arn:${local.part}:iam::aws:policy/AmazonEKSVPCResourceController",
    "arn:${local.part}:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:${local.part}:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
    "arn:${local.part}:iam::aws:policy/AmazonEKS_CNI_Policy",
    "${local.iam}:policy/pds-eks-cluster-*",
  ]
}

data "aws_iam_policy_document" "ci" {
  statement {
    sid       = "Ec2Lecture"
    actions   = ["ec2:Describe*"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [var.region]
    }
  }

  statement {
    sid = "Ec2Reseau"
    actions = [
      "ec2:CreateVpc", "ec2:DeleteVpc", "ec2:ModifyVpcAttribute",
      "ec2:CreateSubnet", "ec2:DeleteSubnet", "ec2:ModifySubnetAttribute",
      "ec2:CreateInternetGateway", "ec2:DeleteInternetGateway",
      "ec2:AttachInternetGateway", "ec2:DetachInternetGateway",
      "ec2:CreateRouteTable", "ec2:DeleteRouteTable",
      "ec2:CreateRoute", "ec2:DeleteRoute",
      "ec2:AssociateRouteTable", "ec2:DisassociateRouteTable",
      "ec2:AllocateAddress", "ec2:ReleaseAddress",
      "ec2:CreateNatGateway", "ec2:DeleteNatGateway",
      "ec2:CreateSecurityGroup", "ec2:DeleteSecurityGroup",
      "ec2:AuthorizeSecurityGroupIngress", "ec2:AuthorizeSecurityGroupEgress",
      "ec2:RevokeSecurityGroupIngress", "ec2:RevokeSecurityGroupEgress",
      "ec2:ModifySecurityGroupRules", "ec2:UpdateSecurityGroupRuleDescriptionsIngress",
      "ec2:UpdateSecurityGroupRuleDescriptionsEgress",
      "ec2:CreateLaunchTemplate", "ec2:DeleteLaunchTemplate",
      "ec2:CreateLaunchTemplateVersion", "ec2:ModifyLaunchTemplate",
      "ec2:CreateTags", "ec2:DeleteTags",
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [var.region]
    }
  }

  statement {
    sid     = "EksCluster"
    actions = ["eks:*"]
    resources = [
      "${local.eks}:cluster/${var.cluster_name}",
      "${local.eks}:nodegroup/${var.cluster_name}/*/*",
      "${local.eks}:addon/${var.cluster_name}/*/*",
      "${local.eks}:access-entry/${var.cluster_name}/*",
    ]
  }

  statement {
    sid       = "EksLecture"
    actions   = ["eks:ListClusters", "eks:DescribeAddonVersions", "eks:DescribeAddonConfiguration"]
    resources = ["*"]
  }

  statement {
    sid       = "EquipeIpsCloudTrail"
    actions   = ["cloudtrail:LookupEvents"]
    resources = ["*"]
  }

  statement {
    sid       = "EquipeMembres"
    actions   = ["iam:GetGroup"]
    resources = ["arn:${local.part}:iam::${local.acct}:group/pds-equipe"]
  }

  statement {
    sid       = "KmsCreation"
    actions   = ["kms:CreateKey", "kms:ListAliases"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [var.region]
    }
  }

  statement {
    sid = "KmsCle"
    actions = [
      "kms:DescribeKey", "kms:GetKeyPolicy", "kms:GetKeyRotationStatus",
      "kms:EnableKeyRotation", "kms:PutKeyPolicy", "kms:ScheduleKeyDeletion",
      "kms:TagResource", "kms:UntagResource", "kms:ListResourceTags", "kms:CreateAlias",
    ]
    resources = ["arn:${local.part}:kms:${var.region}:${local.acct}:key/*"]
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/Project"
      values   = ["pds"]
    }
  }

  statement {
    sid       = "KmsAlias"
    actions   = ["kms:CreateAlias", "kms:DeleteAlias", "kms:UpdateAlias"]
    resources = ["arn:${local.part}:kms:${var.region}:${local.acct}:alias/eks/${var.cluster_name}"]
  }

  statement {
    sid = "Journaux"
    actions = [
      "logs:CreateLogGroup", "logs:DeleteLogGroup", "logs:PutRetentionPolicy",
      "logs:TagResource", "logs:UntagResource", "logs:ListTagsForResource",
      "logs:ListTagsLogGroup",
    ]
    resources = ["arn:${local.part}:logs:${var.region}:${local.acct}:log-group:/aws/eks/${var.cluster_name}/*"]
  }

  statement {
    sid       = "JournauxLecture"
    actions   = ["logs:DescribeLogGroups"]
    resources = ["*"]
  }

  statement {
    sid = "Ecr"
    actions = [
      "ecr:CreateRepository", "ecr:DeleteRepository", "ecr:DescribeRepositories",
      "ecr:PutImageScanningConfiguration", "ecr:PutImageTagMutability",
      "ecr:TagResource", "ecr:UntagResource", "ecr:ListTagsForResource",
      "ecr:GetRepositoryPolicy", "ecr:GetLifecyclePolicy",
      "ecr:BatchDeleteImage", "ecr:ListImages", "ecr:DescribeImages",
      "ecr:BatchCheckLayerAvailability", "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart", "ecr:CompleteLayerUpload", "ecr:PutImage",
      "ecr:BatchGetImage", "ecr:GetDownloadUrlForLayer",
    ]
    resources = ["arn:${local.part}:ecr:${var.region}:${local.acct}:repository/pds-app"]
  }

  statement {
    sid       = "EcrToken"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "Ec2Instances"
    actions = [
      "ec2:RunInstances",
      "ec2:AssociateAddress", "ec2:DisassociateAddress",
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = [var.region]
    }
  }
}

data "aws_iam_policy_document" "ci_iam" {
  statement {
    sid = "IamRoles"
    actions = [
      "iam:CreateRole", "iam:DeleteRole", "iam:GetRole", "iam:TagRole", "iam:UntagRole",
      "iam:UpdateAssumeRolePolicy", "iam:ListRolePolicies", "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole", "iam:ListRoleTags",
    ]
    resources = [
      "${local.iam}:role/pds-eks-cluster-*",
      "${local.iam}:role/default-eks-node-group-*",
    ]
  }

  statement {
    sid       = "IamAttache"
    actions   = ["iam:AttachRolePolicy", "iam:DetachRolePolicy"]
    resources = ["${local.iam}:role/pds-eks-cluster-*", "${local.iam}:role/default-eks-node-group-*"]
    condition {
      test     = "ArnLike"
      variable = "iam:PolicyARN"
      values   = local.managed_policies
    }
  }

  statement {
    sid       = "IamPassRole"
    actions   = ["iam:PassRole"]
    resources = ["${local.iam}:role/pds-eks-cluster-*", "${local.iam}:role/default-eks-node-group-*"]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["eks.amazonaws.com", "ec2.amazonaws.com"]
    }
  }

  statement {
    sid       = "IamSessionContext"
    actions   = ["iam:GetRole"]
    resources = ["${local.iam}:role/pds-github-actions"]
  }

  statement {
    sid = "IamPolitiques"
    actions = [
      "iam:CreatePolicy", "iam:DeletePolicy", "iam:GetPolicy", "iam:GetPolicyVersion",
      "iam:ListPolicyVersions", "iam:CreatePolicyVersion", "iam:DeletePolicyVersion",
      "iam:TagPolicy", "iam:UntagPolicy", "iam:ListPolicyTags",
    ]
    resources = ["${local.iam}:policy/pds-eks-cluster-*"]
  }

  statement {
    sid = "IamOidcEks"
    actions = [
      "iam:CreateOpenIDConnectProvider", "iam:DeleteOpenIDConnectProvider",
      "iam:GetOpenIDConnectProvider", "iam:TagOpenIDConnectProvider",
      "iam:UntagOpenIDConnectProvider", "iam:UpdateOpenIDConnectProviderThumbprint",
      "iam:AddClientIDToOpenIDConnectProvider",
    ]
    resources = ["${local.iam}:oidc-provider/oidc.eks.${var.region}.amazonaws.com/id/*"]
  }

  statement {
    sid       = "IamOidcListe"
    actions   = ["iam:ListOpenIDConnectProviders"]
    resources = ["*"]
  }

  statement {
    sid       = "IamServiceLinkedRoles"
    actions   = ["iam:CreateServiceLinkedRole"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "iam:AWSServiceName"
      values   = ["eks.amazonaws.com", "eks-nodegroup.amazonaws.com"]
    }
  }

  statement {
    sid     = "IamRolesLiesEks"
    actions = ["iam:GetRole"]
    resources = [
      "${local.iam}:role/aws-service-role/eks.amazonaws.com/AWSServiceRoleForAmazonEKS",
      "${local.iam}:role/aws-service-role/eks-nodegroup.amazonaws.com/AWSServiceRoleForAmazonEKSNodegroup",
    ]
  }

  statement {
    sid       = "EtatListe"
    actions   = ["s3:ListBucket"]
    resources = ["arn:${local.part}:s3:::${var.state_bucket}"]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["eks/*"]
    }
  }

  statement {
    sid       = "EtatFichiers"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["arn:${local.part}:s3:::${var.state_bucket}/eks/*"]
  }
}

resource "aws_iam_policy" "ci" {
  name        = "pds-github-actions-limitee"
  description = "Droits de la CI : EKS, VPC, KMS, ECR, journaux et IAM limité par nom"
  policy      = data.aws_iam_policy_document.ci.json
}

resource "aws_iam_role_policy_attachment" "ci_limitee" {
  role       = aws_iam_role.ci.name
  policy_arn = aws_iam_policy.ci.arn
}

resource "aws_iam_policy" "ci_iam" {
  name        = "pds-github-actions-iam"
  description = "Droits de la CI : IAM limité par nom et état Terraform"
  policy      = data.aws_iam_policy_document.ci_iam.json
}

resource "aws_iam_role_policy_attachment" "ci_iam" {
  role       = aws_iam_role.ci.name
  policy_arn = aws_iam_policy.ci_iam.arn
}
