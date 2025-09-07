# VPC A
module "vpc_a" {
  count  = var.enable_vpc_a ? 1 : 0
  source = "./MODULES/vpc"

  # Prefixos e CIDR
  name_prefix = "${var.project_name}-${var.vpc_a_name_prefix}"
  vpc_cidr    = var.vpc_a_cidr

  # IGW/RT
  create_internet_gateway = var.create_internet_gateway

  # Subnets públicas
  map_public_ip_on_launch = var.map_public_ip_on_launch
  public_subnet_cidrs     = var.vpc_a_public_subnet_cidrs
  public_subnet_azs       = var.vpc_a_public_subnet_azs
  public_subnet_count     = var.vpc_a_public_subnet_count
  public_subnet_newbits   = var.vpc_a_public_subnet_newbits

  # Tags
  tags = merge(var.tags, {
    VPC = "A"
  })
}

# VPC B
module "vpc_b" {
  count  = var.enable_vpc_b ? 1 : 0
  source = "./MODULES/vpc"

  # Prefixos e CIDR
  name_prefix = "${var.project_name}-${var.vpc_b_name_prefix}"
  vpc_cidr    = var.vpc_b_cidr

  # IGW/RT
  create_internet_gateway = var.create_internet_gateway

  # Subnets públicas
  map_public_ip_on_launch = var.map_public_ip_on_launch
  public_subnet_cidrs     = var.vpc_b_public_subnet_cidrs
  public_subnet_azs       = var.vpc_b_public_subnet_azs
  public_subnet_count     = var.vpc_b_public_subnet_count
  public_subnet_newbits   = var.vpc_b_public_subnet_newbits

  # Tags
  tags = merge(var.tags, {
    VPC = "B"
  })
}

# (Opcional/futuro) — pronto para acoplar:
# module "vpc_peering" {
#   source   = "./MODULES/vpc_peering"
#   vpc_id_a = module.vpc_a.vpc_id
#   vpc_id_b = module.vpc_b.vpc_id
#   cidr_a   = module.vpc_a.vpc_cidr
#   cidr_b   = module.vpc_b.vpc_cidr
#   # O módulo de peering deve criar rotas nas route tables de cada lado.
# }


# EC2 na VPC A
module "ec2_a" {
  count  = (var.enable_ec2_a && var.enable_vpc_a) ? 1 : 0
  source = "./Modules/EC2"

  name_prefix         = "${var.project_name}-ec2-a"
  vpc_id              = module.vpc_a[0].vpc_id
  subnet_id           = module.vpc_a[0].public_subnet_ids[0] # ou private_subnet_ids[0]
  associate_public_ip = true                                 # se private: false
  instance_type       = var.instance_type
  ami_id              = var.ami_id

  create_security_group = true
  allow_ssh_from_cidrs  = []
  allow_icmp            = true
  allow_http            = false

  public_key_path = "~/.ssh/id_ed25519.pub"
  tags            = var.tags
}


# EC2 na VPC B
module "ec2_b" {
  count  = (var.enable_ec2_b && var.enable_vpc_b) ? 1 : 0
  source = "./Modules/EC2"

  name_prefix         = "${var.project_name}-ec2-b"
  vpc_id              = module.vpc_b[0].vpc_id
  subnet_id           = module.vpc_b[0].public_subnet_ids[0] # ou private_subnet_ids[0]
  associate_public_ip = true                                 # se private: false
  instance_type       = var.instance_type
  ami_id              = var.ami_id

  create_security_group = true
  allow_ssh_from_cidrs  = []
  allow_icmp            = true
  allow_http            = false

  public_key_path = "~/.ssh/id_ed25519.pub"
  tags            = var.tags
}
# ----------------
# Bucket de LOGS
# ----------------
module "s3_logs" {
  count  = var.enable_s3_logs ? 1 : 0
  source = "./Modules/S3"

  bucket_name_prefix = "${var.project_name}-logs"
  enable_versioning  = true

  tags = {
    Project = var.project_name
    Env     = "dev"
    Role    = "logs"
  }
}

# ----------------
# Bucket de DADOS
# ----------------
module "s3_data" {
  count  = var.enable_s3_data ? 1 : 0
  source = "./Modules/S3"

  bucket_name_prefix = "${var.project_name}-data"
  enable_versioning  = true
  sse_algorithm      = "AES256"

  lifecycle_rules = [
    {
      id              = "expire-old-objects"
      enabled         = true
      expiration_days = 90
      transitions = [
        { days = 30, storage_class = "STANDARD_IA" },
        { days = 60, storage_class = "GLACIER" }
      ]
    }
  ]

  logging = {
    target_bucket = module.s3_logs[0].bucket_id
    target_prefix = "access-logs/"
  }

  tags = {
    Project = var.project_name
    Env     = "dev"
    Role    = "data"
  }
}
