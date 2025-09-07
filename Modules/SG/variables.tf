
# `MODULES/security_group/variables.tf`

variable "name_prefix" {
  description = "Prefixo para nomear o SG (ex.: tf-lab-a-web)"
  type        = string
}

variable "vpc_id" {
  description = "ID da VPC onde o SG será criado"
  type        = string
}

variable "description" {
  description = "Descrição do Security Group"
  type        = string
  default     = "Managed by Terraform"
}

variable "create_egress_all" {
  description = "Cria egress all (-1) para 0.0.0.0/0 por padrão"
  type        = bool
  default     = true
}

# Conveniências para ingress
variable "allow_ssh_from_cidrs" {
  description = "Lista de CIDRs permitidos para SSH (22)"
  type        = list(string)
  default     = []
}

variable "allow_http" {
  description = "Se true, abre HTTP (porta 80) para 0.0.0.0/0"
  type        = bool
  default     = false
}

variable "allow_icmp" {
  description = "Se true, libera ICMP (ping) para 0.0.0.0/0"
  type        = bool
  default     = false
}

# Regras extras (ingress/egress) — genéricas
# Campos opcionais devem ser null quando não usados.
variable "extra_ingress_rules" {
  description = <<-EOT
    Regras adicionais de INGRESS. Cada item suporta:
      description, ip_protocol, from_port, to_port,
      cidr_ipv4, cidr_ipv6, referenced_security_group_id, prefix_list_id
  EOT
  type = list(object({
    description                  = optional(string, null)
    ip_protocol                  = string
    from_port                    = number
    to_port                      = number
    cidr_ipv4                    = optional(string, null)
    cidr_ipv6                    = optional(string, null)
    referenced_security_group_id = optional(string, null)
    prefix_list_id               = optional(string, null)
  }))
  default = []
}

variable "extra_egress_rules" {
  description = <<-EOT
    Regras adicionais de EGRESS. Cada item suporta:
      description, ip_protocol, from_port, to_port,
      cidr_ipv4, cidr_ipv6, referenced_security_group_id, prefix_list_id
  EOT
  type = list(object({
    description                  = optional(string, null)
    ip_protocol                  = string
    from_port                    = number
    to_port                      = number
    cidr_ipv4                    = optional(string, null)
    cidr_ipv6                    = optional(string, null)
    referenced_security_group_id = optional(string, null)
    prefix_list_id               = optional(string, null)
  }))
  default = []
}

variable "tags" {
  description = "Tags extras aplicadas ao SG e às regras"
  type        = map(string)
  default     = {}
}
