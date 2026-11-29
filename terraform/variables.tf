# variables.tf : les entrées de l'infrastructure principale.
# Les valeurs sont dans terraform.tfvars, ignoré par Git.

variable "region" {
  type        = string
  description = "Région AWS du projet, la même que celle du bucket d'état"
}

variable "project" {
  type        = string
  description = "Nom du projet, utilisé dans les étiquettes"
  default     = "pds"
}

variable "vpc_cidr" {
  type        = string
  description = "Plage d'adresses du VPC. /16 = 65 536 adresses, découpées en sous-réseaux."
  default     = "10.0.0.0/16"
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Crée la NAT gateway (environ 0,045 $ par heure). À activer seulement quand les noeuds en ont besoin."
  default     = false # par sécurité : sans demande explicite, rien de payant n'est créé
}
