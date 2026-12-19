# Accès console EKS en lecture seule pour l'équipe : un rôle permanent que
# chacun assume (Switch Role). Aucun ARN ni secret dans le dépôt.
data "aws_iam_policy_document" "viewer_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = ["arn:${local.part}:iam::${local.acct}:root"]
    }
  }
}

resource "aws_iam_role" "viewer" {
  name                 = "pds-eks-viewer"
  assume_role_policy   = data.aws_iam_policy_document.viewer_trust.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "viewer" {
  statement {
    sid = "EksLecture"
    actions = [
      "eks:ListClusters", "eks:DescribeCluster", "eks:AccessKubernetesApi",
      "eks:ListNodegroups", "eks:DescribeNodegroup",
      "eks:ListAddons", "eks:DescribeAddon",
      "eks:ListUpdates", "eks:DescribeUpdate",
      "eks:ListAccessEntries", "eks:DescribeAccessEntry",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "viewer" {
  name   = "eks-lecture"
  role   = aws_iam_role.viewer.id
  policy = data.aws_iam_policy_document.viewer.json
}

# Qui peut assumer le rôle : les membres du groupe pds-equipe.
resource "aws_iam_group" "equipe" {
  name = "pds-equipe"
}

data "aws_iam_policy_document" "equipe" {
  statement {
    actions   = ["sts:AssumeRole"]
    resources = [aws_iam_role.viewer.arn]
  }
}

resource "aws_iam_group_policy" "equipe" {
  name   = "assumer-eks-viewer"
  group  = aws_iam_group.equipe.name
  policy = data.aws_iam_policy_document.equipe.json
}
