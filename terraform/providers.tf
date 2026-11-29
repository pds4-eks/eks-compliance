# providers.tf : règle le provider AWS.
# Les identifiants ne sont pas ici : Terraform lit le profil de la CLI (AWS_PROFILE).

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = var.project
      ManagedBy = "terraform"
    }
  }
}
