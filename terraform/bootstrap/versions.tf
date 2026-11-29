# versions.tf : fige les versions dont dépend ce dossier.
# Sans cela, chaque membre de l'équipe pourrait utiliser un outil différent
# et obtenir des résultats différents.

terraform {
  # Version minimale de Terraform lui-même.
  required_version = "~> 1.17"

  required_providers {
    # Un provider est le plugin qui sait parler à un service. Celui-ci parle à AWS.
    aws = {
      source  = "hashicorp/aws" # d'où le télécharger : le registre officiel
      version = "~> 5.0"        # toute version 5.x, jamais la 6 : pas de mise à jour surprise
    }
  }
}
