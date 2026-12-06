provider "aws" {
  region = var.region
}

# Un seul fournisseur OIDC GitHub par compte AWS.
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# Seule la branche main de ce dépôt peut assumer le rôle : ni une autre branche,
# ni un autre dépôt, ni une pull request.
data "aws_iam_policy_document" "trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${var.github_sub_prefix}:ref:refs/heads/main"]
    }
  }
}

resource "aws_iam_role" "ci" {
  name                 = "pds-github-actions"
  description          = "Rôle de la CI GitHub Actions (compliance-scan, destroy-manuel, test-oidc)"
  assume_role_policy   = data.aws_iam_policy_document.trust.json
  max_session_duration = 7200
}

resource "aws_iam_role_policy_attachment" "ci" {
  for_each   = toset(var.ci_policy_arns)
  role       = aws_iam_role.ci.name
  policy_arn = each.value
}
