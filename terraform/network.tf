# network.tf : le réseau du cluster.
# Tout est gratuit, sauf la NAT gateway, qui est facultative (variable enable_nat_gateway).

# --- Données lues, sans rien créer -------------------------------------------------------

# Les zones de disponibilité de la région : des datacenters distincts.
data "aws_availability_zones" "available" {
  state = "available"
}

# --- Calculs intermédiaires --------------------------------------------------------------

locals {
  # On garde les deux premières zones.
  azs = slice(data.aws_availability_zones.available.names, 0, 2)

  # cidrsubnet découpe le /16 en /24 (256 adresses chacun).
  # Publics : 10.0.0.0/24 et 10.0.1.0/24. Privés : 10.0.10.0/24 et 10.0.11.0/24.
  public_subnets  = [for i, az in local.azs : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnets = [for i, az in local.azs : cidrsubnet(var.vpc_cidr, 8, i + 10)]
}

# --- Le VPC ------------------------------------------------------------------------------

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true # EKS en a besoin pour que les noeuds retrouvent l'API du cluster

  tags = {
    Name = "${var.project}-vpc"
  }
}

# La porte du VPC vers Internet.
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project}-igw"
  }
}

# --- Sous-réseaux publics : pour ce qui doit être joignable depuis Internet --------------

resource "aws_subnet" "public" {
  count = length(local.azs) # une ressource par zone : public[0], public[1]

  vpc_id                  = aws_vpc.main.id
  cidr_block              = local.public_subnets[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false # aucune machine ne reçoit d'adresse publique par défaut

  tags = {
    Name                     = "${var.project}-public-${local.azs[count.index]}"
    "kubernetes.io/role/elb" = "1" # Kubernetes y placera les load balancers publics
  }
}

# Route : tout le trafic vers Internet passe par l'Internet gateway.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project}-public"
  }
}

resource "aws_route_table_association" "public" {
  count = length(local.azs)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# --- Sous-réseaux privés : pour les noeuds du cluster ------------------------------------

resource "aws_subnet" "private" {
  count = length(local.azs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = local.private_subnets[count.index]
  availability_zone = local.azs[count.index]

  tags = {
    Name                              = "${var.project}-private-${local.azs[count.index]}"
    "kubernetes.io/role/internal-elb" = "1" # load balancers internes seulement
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project}-private"
  }
}

resource "aws_route_table_association" "private" {
  count = length(local.azs)

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# --- La NAT gateway : facultative et payante ---------------------------------------------
# count = 0 ou 1 : la ressource existe seulement si enable_nat_gateway vaut true.

resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway ? 1 : 0
  domain = "vpc"

  tags = {
    Name = "${var.project}-nat"
  }
}

resource "aws_nat_gateway" "main" {
  count = var.enable_nat_gateway ? 1 : 0

  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public[0].id # une seule NAT, dans la première zone : économie
  depends_on    = [aws_internet_gateway.main]

  tags = {
    Name = "${var.project}-nat"
  }
}

# Route des sous-réseaux privés vers la NAT : ils peuvent SORTIR, mais personne ne peut ENTRER.
resource "aws_route" "private_nat" {
  count = var.enable_nat_gateway ? 1 : 0

  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[0].id
}
