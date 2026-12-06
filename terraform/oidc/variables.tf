variable "region" {
  description = "Région AWS du projet"
  type        = string
  default     = "eu-north-1"
}

variable "github_repo" {
  description = "Dépôt GitHub autorisé à assumer le rôle (organisation/dépôt)"
  type        = string
  default     = "pds4-eks/eks-compliance"
}

variable "ci_policy_arns" {
  description = "Politiques attachées au rôle de la CI. À réduire au strict nécessaire (guide 6.1)."
  type        = list(string)
  default     = ["arn:aws:iam::aws:policy/AdministratorAccess"]
}
