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
  default     = []
}

variable "cluster_name" {
  description = "Nom du cluster EKS"
  type        = string
  default     = "pds-eks"
}

variable "state_bucket" {
  description = "Bucket S3 de l'état Terraform (pas de valeur par défaut : il ne va pas dans le dépôt)"
  type        = string
}
