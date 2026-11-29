# outputs.tf : ce que Terraform affiche à la fin.
# Cette sortie sert surtout à prouver que l'état est bien écrit dans S3.

output "region" {
  description = "Région de l'infrastructure"
  value       = var.region
}
