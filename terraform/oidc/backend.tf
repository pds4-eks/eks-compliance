# État séparé de celui du cluster (eks/terraform.tfstate) : une erreur ici
# ne peut pas toucher au cluster. Le bucket et la région viennent de ../backend.hcl.
terraform {
  backend "s3" {
    key          = "oidc/terraform.tfstate"
    use_lockfile = true
  }
}
