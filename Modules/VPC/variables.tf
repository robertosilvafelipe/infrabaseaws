
# `modules/vpc/variables.tf`

variable "name_prefix" {
  description = "Prefixo para nomear recursos (ex.: tf-lab-a)"
  type        = string
  default     = "vpc"
  validation {
    condition     = length(var.name_prefix) > 0
    error_message = "name_prefix não pode ser vazio."
  }
}

variable "vpc_cidr" {
  description = "CIDR da VPC (ex.: 10.10.0.0/16)"
  type        = string
}

variable "enable_dns_support" {
  description = "Habilita DNS na VPC"
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Habilita hostnames DNS na VPC"
  type        = bool
  default     = true
}

variable "create_internet_gateway" {
  description = "Cria Internet Gateway e rota default 0.0.0.0/0"
  type        = bool
  default     = true
}

variable "map_public_ip_on_launch" {
  description = "Define se instâncias em subnets públicas recebem IP público automaticamente"
  type        = bool
  default     = true
}

variable "public_subnet_cidrs" {
  description = <<-EOT
    Lista explícita de CIDRs para subnets públicas. Se definida, tem precedência.
    Ex.: ["10.10.1.0/24", "10.10.2.0/24"]
  EOT
  type        = list(string)
  default     = null
}

variable "public_subnet_azs" {
  description = <<-EOT
    Lista de AZs a usar para as subnets públicas (mesmo tamanho de public_subnet_cidrs ou public_subnet_count).
    Se omitida, o módulo seleciona automaticamente as primeiras N AZs disponíveis.
  EOT
  type        = list(string)
  default     = null
}

variable "public_subnet_count" {
  description = "Quantidade de subnets públicas quando geração automática é usada (ignorada se public_subnet_cidrs estiver definida)"
  type        = number
  default     = 2
}

variable "public_subnet_newbits" {
  description = "Tamanho do incremento de bits para derivar subnets públicas a partir do CIDR da VPC (ex.: 8 -> /24, quando VPC é /16)"
  type        = number
  default     = 8
}

variable "tags" {
  description = "Tags adicionais aplicadas a todos os recursos"
  type        = map(string)
  default     = {}
}
