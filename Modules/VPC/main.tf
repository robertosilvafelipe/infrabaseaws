terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  base_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "vpc"
    },
    var.tags
  )

  # Quando public_subnet_cidrs é fornecida, usa-se seu comprimento.
  computed_public_count = var.public_subnet_cidrs != null ? length(var.public_subnet_cidrs) : var.public_subnet_count

  # Seleção das AZs:
  # 1) Se o usuário passou public_subnet_azs, usa-as.
  # 2) Senão, usa as primeiras N AZs disponíveis.
  azs_for_public = coalesce(
    var.public_subnet_azs,
    slice(data.aws_availability_zones.available.names, 0, local.computed_public_count)
  )

  # Mapa indexado para facilitar for_each consistente e determinístico.
  public_indexes = { for i in range(local.computed_public_count) : i => i }

  # CIDRs para subnets públicas:
  # - Se usuário forneceu explicitamente, usa-as.
  # - Caso contrário, deriva a partir do CIDR da VPC com cidrsubnet, garantindo tamanho consistente.
  derived_public_cidrs = (
    var.public_subnet_cidrs != null
    ? var.public_subnet_cidrs
    : [for i in range(local.computed_public_count) : cidrsubnet(var.vpc_cidr, var.public_subnet_newbits, i)]
  )
}

resource "aws_vpc" "vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames

  tags = merge(local.base_tags, {
    Name = "${var.name_prefix}-vpc"
  })
}

# Internet Gateway (opcional)
resource "aws_internet_gateway" "igw" {
  count  = var.create_internet_gateway ? 1 : 0
  vpc_id = aws_vpc.vpc.id
  tags = merge(local.base_tags, {
    Name = "${var.name_prefix}-igw"
  })
}

# Subnets públicas
resource "aws_subnet" "public" {
  for_each = local.public_indexes

  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = local.derived_public_cidrs[each.key]
  availability_zone       = local.azs_for_public[each.key]
  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(local.base_tags, {
    Name = "${var.name_prefix}-public-${each.key}"
    Tier = "public"
  })
}

# Route table pública única
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.vpc.id
  tags = merge(local.base_tags, {
    Name = "${var.name_prefix}-rt-public"
  })
}

# Rota default para a Internet (se IGW existir)
resource "aws_route" "public_default" {
  count                  = var.create_internet_gateway ? 1 : 0
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw[0].id
}

# Associação das subnets públicas à route table pública
resource "aws_route_table_association" "public_assoc" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}
