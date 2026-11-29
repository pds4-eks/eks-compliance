# main.tf : ce qu'on construit.
# Un bucket S3 qui stockera l'état de Terraform pour toute l'équipe.
# Depuis la version 4 du provider AWS, la configuration d'un bucket est répartie
# en plusieurs ressources : c'est pourquoi un bucket en demande quatre.

# 1. Le bucket lui-même.
resource "aws_s3_bucket" "tfstate" {
  bucket = var.state_bucket_name

  # Garde-fou : un `terraform destroy` refusera de supprimer ce bucket.
  # Sans lui, on perdrait l'état de toute l'infrastructure.
  lifecycle {
    prevent_destroy = true
  }
}

# 2. L'historique : chaque version de l'état est conservée.
# Si l'état est corrompu, on revient à la version précédente.
resource "aws_s3_bucket_versioning" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id # référence : Terraform en déduit l'ordre de création

  versioning_configuration {
    status = "Enabled"
  }
}

# 3. Le chiffrement : l'état peut contenir des secrets en clair.
resource "aws_s3_bucket_server_side_encryption_configuration" "tfstate" {
  bucket = aws_s3_bucket.tfstate.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# 4. Aucun accès public, quoi qu'il arrive.
resource "aws_s3_bucket_public_access_block" "tfstate" {
  bucket                  = aws_s3_bucket.tfstate.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
