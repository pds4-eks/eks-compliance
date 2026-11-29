# backend.tf : où Terraform range son état.
# Ici, on ne met que les réglages qui ne changent jamais. Le nom du bucket et la région
# viennent de backend.hcl (ignoré par Git), car un bloc backend ne peut pas lire de variables.

terraform {
  backend "s3" {
    key          = "eks/terraform.tfstate" # chemin du fichier d'état dans le bucket
    encrypt      = true                    # état chiffré dans le bucket
    use_lockfile = true                    # verrou : deux apply simultanés sont impossibles
  }
}
