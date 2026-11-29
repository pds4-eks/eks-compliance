# outputs.tf : ce que Terraform affiche à la fin, et que d'autres dossiers pourront lire.
# Le nom du bucket sera réutilisé par backend.tf, dans l'infrastructure principale.

output "state_bucket" {
  description = "Nom du bucket qui contient l'état Terraform"
  value       = aws_s3_bucket.tfstate.bucket
}

output "region" {
  description = "Région du bucket"
  value       = var.region
}
