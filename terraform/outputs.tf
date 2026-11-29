# outputs.tf : ce que Terraform affiche à la fin.
# Cette sortie sert surtout à prouver que l'état est bien écrit dans S3.

output "region" {
  description = "Région de l'infrastructure"
  value       = var.region
}

output "vpc_id" {
  description = "Identifiant du VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Sous-réseaux publics"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Sous-réseaux privés, pour les noeuds du cluster"
  value       = aws_subnet.private[*].id
}

output "nat_gateway_enabled" {
  description = "La NAT gateway est-elle créée ?"
  value       = var.enable_nat_gateway
}
