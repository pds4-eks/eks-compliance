# providers.tf : règle le provider AWS.
# Les identifiants ne sont PAS ici : Terraform les lit dans le profil de votre CLI
# (AWS_PROFILE), pour qu'aucune clé ne se retrouve jamais dans le code.

provider "aws" {
  region = var.region

  # Étiquettes ajoutées automatiquement à TOUTES les ressources créées.
  # Elles permettent de retrouver qui a créé quoi, et de filtrer la facture.
  default_tags {
    tags = {
      Project   = var.project
      ManagedBy = "terraform"
    }
  }
}
