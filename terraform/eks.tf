# eks.tf : le cluster EKS et ses noeuds.
# On utilise le module communautaire, qui crée pour nous les rôles IAM, les groupes de
# sécurité, le fournisseur OIDC et le groupe de noeuds.

data "aws_caller_identity" "acces" {}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0" # toute 20.x : la 21 exigerait le provider AWS 6

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  # Sans cette ligne, AWS applique le support étendu (facturé en plus).
  cluster_upgrade_policy = {
    support_type = "STANDARD"
  }

  # Réseau : les noeuds vivent dans les sous-réseaux PRIVES.
  vpc_id     = aws_vpc.main.id
  subnet_ids = aws_subnet.private[*].id

  # --- L'API du cluster : joignable seulement depuis votre adresse ---------------------
  cluster_endpoint_public_access       = true
  cluster_endpoint_public_access_cidrs = var.admin_cidrs
  cluster_endpoint_private_access      = true # les noeuds la joignent par l'intérieur du VPC

  # Le créateur du cluster (vous) devient administrateur.
  enable_cluster_creator_admin_permissions = true

  # Lecture seule pour l'équipe, via un rôle permanent (créé dans terraform/oidc)
  access_entries = {
    viewer = {
      principal_arn = "arn:aws:iam::${data.aws_caller_identity.acces.account_id}:role/pds-eks-viewer"
      policy_associations = {
        view = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAdminViewPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  # --- Journaux d'audit du plan de contrôle, conservés 7 jours (coût limité) -----------
  cluster_enabled_log_types              = ["api", "audit", "authenticator"]
  cloudwatch_log_group_retention_in_days = 7

  # --- Chiffrement des Secrets Kubernetes avec une clé KMS -----------------------------
  create_kms_key                  = true
  kms_key_deletion_window_in_days = 7 # délai minimal avant suppression de la clé
  cluster_encryption_config = {
    resources = ["secrets"]
  }

  # --- Composants réseau et DNS du cluster ---------------------------------------------
  cluster_addons = {
    vpc-cni = {
      most_recent    = true
      before_compute = true # configuré AVANT la création des noeuds
      # Active l'application des NetworkPolicy : sans cela, elles existent mais ne bloquent rien.
      configuration_values = jsonencode({
        enableNetworkPolicy = "true"
      })
    }
    kube-proxy = {
      most_recent = true
    }
    coredns = {
      most_recent = true
    }
  }

  # --- Les noeuds ------------------------------------------------------------------------
  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_x86_64_STANDARD" # système récent, architecture x86 (les images de Goat)
      instance_types = ["c7i-flex.large"]       # seul type autorisé par l offre gratuite et assez grand pour les pods
      capacity_type  = "ON_DEMAND"              # à la demande : le Spot ne démarrait pas sur ce compte
      min_size       = 2
      max_size       = 2
      desired_size   = 2
      timeouts       = { create = "20m", update = "20m", delete = "20m" }

      # Protection des métadonnées : IMDSv2 obligatoire, et un pod ne peut plus les joindre.
      # C'est ce qui empêche un pod compromis de voler les identifiants du noeud.
      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = 1
      }
    }
  }

  # La route vers la NAT doit exister AVANT les noeuds, sinon ils ne peuvent pas rejoindre le cluster.
  depends_on = [aws_route.private_nat]
}
