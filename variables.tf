variable "project_name" {
  description = "Nome base para compor prefixos e tags"
  type        = string
  default     = "tf-lab"
}

variable "aws_region" {
  description = "Região AWS"
  type        = string
  default     = "sa-east-1"
}

variable "aws_profile" {
  description = "Profile local AWS CLI"
  type        = string
  default     = "default"
}

variable "tags" {
  description = "Tags padrão aplicadas nos módulos"
  type        = map(string)
  default = {
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

# --- Config de VPC A ---
variable "vpc_a_name_prefix" {
  description = "Prefixo de nomes da VPC A"
  type        = string
  default     = "vpc-a"
}

variable "vpc_a_cidr" {
  description = "CIDR da VPC A (sem overlap com VPC B)"
  type        = string
  default     = "10.10.0.0/16"
}

variable "vpc_a_public_subnet_count" {
  description = "Qtd de subnets públicas na VPC A (modo automático)"
  type        = number
  default     = 1
}

variable "vpc_a_public_subnet_newbits" {
  description = "Novos bits para derivar as subnets públicas da VPC A (ex.: 8 => /24 se VPC é /16)"
  type        = number
  default     = 8
}

variable "vpc_a_public_subnet_cidrs" {
  description = "Lista explícita de CIDRs para subnets públicas da VPC A (se informada, tem precedência sobre modo automático)"
  type        = list(string)
  default     = null
}

variable "vpc_a_public_subnet_azs" {
  description = "Lista de AZs para subnets públicas da VPC A; se vazia, o módulo seleciona automaticamente"
  type        = list(string)
  default     = null
}

# --- Config de VPC B ---
variable "vpc_b_name_prefix" {
  description = "Prefixo de nomes da VPC B"
  type        = string
  default     = "vpc-b"
}

variable "vpc_b_cidr" {
  description = "CIDR da VPC B (sem overlap com VPC A)"
  type        = string
  default     = "10.20.0.0/16"
}

variable "vpc_b_public_subnet_count" {
  description = "Qtd de subnets públicas na VPC B (modo automático)"
  type        = number
  default     = 1
}

variable "vpc_b_public_subnet_newbits" {
  description = "Novos bits para derivar as subnets públicas da VPC B"
  type        = number
  default     = 8
}

variable "vpc_b_public_subnet_cidrs" {
  description = "Lista explícita de CIDRs para subnets públicas da VPC B"
  type        = list(string)
  default     = null
}

variable "vpc_b_public_subnet_azs" {
  description = "Lista de AZs para subnets públicas da VPC B; se vazia, o módulo seleciona automaticamente"
  type        = list(string)
  default     = null
}

# Sinais comuns dos dois módulos
variable "create_internet_gateway" {
  description = "Criar IGW nas VPCs e rota 0.0.0.0/0?"
  type        = bool
  default     = true
}

variable "map_public_ip_on_launch" {
  description = "Definir IP público automático nas subnets públicas?"
  type        = bool
  default     = true
}

variable "ami_id" {
  description = "AMI ID para as instâncias (se definido, tem prioridade sobre filtros do módulo)"
  type        = string
  default     = null
}

# -------------------------
# Variáveis globais S3
# -------------------------


# S3: versionamento global (pode ser sobrescrito no módulo)
variable "s3_enable_versioning" {
  description = "Habilita versionamento nos buckets S3"
  type        = bool
  default     = true
}

# S3: algoritmo de criptografia
variable "s3_sse_algorithm" {
  description = "Algoritmo de criptografia em repouso (AES256 ou aws:kms)"
  type        = string
  default     = "AES256"
}

# S3: ID da chave KMS (se usar aws:kms)
variable "s3_kms_key_id" {
  description = "ARN/ID da KMS Key quando sse_algorithm=aws:kms"
  type        = string
  default     = null
}

# -------------------------
# Variáveis de EC2
# -------------------------
variable "instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t2.micro"
}

# -------------------------
# Flags de criação (enable/disable)
# -------------------------
variable "enable_vpc_a" {
  description = "Cria a VPC A"
  type        = bool
  default     = true
}

variable "enable_vpc_b" {
  description = "Cria a VPC B"
  type        = bool
  default     = true
}

variable "enable_ec2_a" {
  description = "Cria a EC2 na VPC A"
  type        = bool
  default     = true
}

variable "enable_ec2_b" {
  description = "Cria a EC2 na VPC B"
  type        = bool
  default     = true
}

variable "enable_s3_logs" {
  description = "Cria o bucket S3 de logs"
  type        = bool
  default     = true
}

variable "enable_s3_data" {
  description = "Cria o bucket S3 de dados"
  type        = bool
  default     = true
}

# -------------------------
# Segurança / SG
# -------------------------
variable "allow_ssh_from_cidrs" {
  description = "Lista de CIDRs permitidos para SSH (ex.: [\"1.2.3.4/32\"])"
  type        = list(string)
  default     = []
}