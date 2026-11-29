# ecr.tf : le dépôt privé d'images.

resource "aws_ecr_repository" "app" {
  name                 = "${var.project}-app"
  image_tag_mutability = "IMMUTABLE" # un tag ne peut jamais être réécrit : l'image scannée est celle qui tourne
  force_delete         = true        # permet de le détruire avec ses images (acceptable pour un projet)

  # Chaque image envoyée est analysée par ECR.
  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }
}
