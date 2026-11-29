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
