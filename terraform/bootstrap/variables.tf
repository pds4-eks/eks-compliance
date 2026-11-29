# variables.tf : déclare les entrées de ce dossier.
# On déclare ici (nom, type, description), on donne les valeurs dans terraform.tfvars.

variable "region" {
  type        = string
  description = "Région AWS du projet. Une seule région pour tout le projet."
}

variable "project" {
  type        = string
  description = "Nom du projet, utilisé dans les étiquettes."
  default     = "PDS" # valeur par défaut : la variable devient facultative
}

variable "state_bucket_name" {
  type        = string
  description = "Nom du bucket de l'état Terraform. Unique dans le monde entier."

  # Validation : Terraform refuse un nom invalide AVANT de contacter AWS.
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.state_bucket_name))
    error_message = "Le nom doit faire 3 à 63 caractères : minuscules, chiffres, points et tirets."
  }
}
