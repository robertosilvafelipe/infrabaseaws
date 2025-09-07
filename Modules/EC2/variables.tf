variable "name_prefix" {
  description = "Prefixo para identificar recursos (ex.: tf-lab-ec2-a)"
  type        = string
}

variable "subnet_id" {
  description = "Subnet onde a EC2 será criada"
  type        = string
}

variable "vpc_id" {
  description = "VPC da instância (necessário para criar SG gerenciado)"
  type        = string
}

variable "instance_type" {
  description = "Tipo da instância"
  type        = string
  default     = "t3.micro"
}

variable "associate_public_ip" {
  description = "Associa IP público (útil em subnet pública)"
  type        = bool
  default     = true
}

# ---------- AMI ---------- # 
variable "ami_owners" {
  description = "Lista de owners para busca da AMI"
  type        = list(string)
  default     = ["137112412989"] # Amazon (AL2023)
}

variable "ami_filters" {
  description = "Filtros para a AMI (par chave/valores). Padrão: Amazon Linux 2023 x86_64"
  type = list(object({
    name   = string
    values = list(string)
  }))
  default = [
    {
      name   = "name"
      values = ["al2023-ami-*x86_64*"]
    }
  ]
}

variable "ami_id" {
  description = "AMI ID para a instância (se definido, tem prioridade sobre filtros)"
  type        = string
  default     = null
}

variable "ami_most_recent" {
  description = "Seleciona a AMI mais recente que casar com os filtros"
  type        = bool
  default     = true
}

# ---------- Key Pair ---------- # 
variable "create_key_pair" {
  description = "Cria um key pair a partir de um arquivo .pub"
  type        = bool
  default     = false
}

variable "public_key_path" {
  description = "Caminho do arquivo .pub (requerido se create_key_pair=true)"
  type        = string
  default     = null
}

variable "key_name" {
  description = "Nome do key pair existente a ser usado (ignorado se create_key_pair=true)"
  type        = string
  default     = null
}

# ---------- Security Group ---------- # 
variable "create_security_group" {
  description = "Cria um SG gerenciado pelo módulo"
  type        = bool
  default     = true
}

variable "security_group_ids" {
  description = "Lista de SGs existentes para associar na instância (ignorado se create_security_group=true)"
  type        = list(string)
  default     = null
}

variable "allow_ssh_from_cidrs" {
  description = "CIDRs permitidos para SSH (22) quando create_security_group=true"
  type        = list(string)
  default     = ["187.12.34.56/32"]
}

variable "allow_http" {
  description = "Permitir HTTP (porta 80) quando create_security_group=true"
  type        = bool
  default     = false
}

variable "allow_icmp" {
  description = "Permitir ICMP (ping) quando create_security_group=true"
  type        = bool
  default     = true
}

# ---------- Tags ---------- #
variable "tags" {
  description = "Tags adicionais aplicadas a todos os recursos"
  type        = map(string)
  default     = {}
}


