terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

locals {
  base_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "security_group"
    },
    var.tags
  )
}

# Security Group em si
resource "aws_security_group" "this" {
  name        = "${var.name_prefix}-sg"
  description = var.description
  vpc_id      = var.vpc_id
  tags        = merge(local.base_tags, { Name = "${var.name_prefix}-sg" })
}

# -----------------------
# INGRESS - conveniências
# -----------------------

# SSH por lista de CIDRs
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each          = toset(var.allow_ssh_from_cidrs)
  security_group_id = aws_security_group.this.id
  description       = "SSH"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = each.value
}

# HTTP opcional (0.0.0.0/0)
resource "aws_vpc_security_group_ingress_rule" "http" {
  count             = var.allow_http ? 1 : 0
  security_group_id = aws_security_group.this.id
  description       = "HTTP"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# ICMP opcional (0.0.0.0/0)
resource "aws_vpc_security_group_ingress_rule" "icmp" {
  count             = var.allow_icmp ? 1 : 0
  security_group_id = aws_security_group.this.id
  description       = "ICMP"
  ip_protocol       = "icmp"
  from_port         = -1
  to_port           = -1
  cidr_ipv4         = "0.0.0.0/0"
}

# -----------------------
# INGRESS - regras extras
# -----------------------
resource "aws_vpc_security_group_ingress_rule" "extra" {
  for_each          = { for idx, r in var.extra_ingress_rules : idx => r }
  security_group_id = aws_security_group.this.id

  description                  = try(each.value.description, null)
  ip_protocol                  = each.value.ip_protocol
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  cidr_ipv4                    = try(each.value.cidr_ipv4, null)
  cidr_ipv6                    = try(each.value.cidr_ipv6, null)
  referenced_security_group_id = try(each.value.referenced_security_group_id, null)
  prefix_list_id               = try(each.value.prefix_list_id, null)
}

# -----------------------
# EGRESS
# -----------------------

# Egress all (opcional)
resource "aws_vpc_security_group_egress_rule" "all" {
  count             = var.create_egress_all ? 1 : 0
  security_group_id = aws_security_group.this.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Egress extras
resource "aws_vpc_security_group_egress_rule" "extra" {
  for_each          = { for idx, r in var.extra_egress_rules : idx => r }
  security_group_id = aws_security_group.this.id

  description                  = try(each.value.description, null)
  ip_protocol                  = each.value.ip_protocol
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  cidr_ipv4                    = try(each.value.cidr_ipv4, null)
  cidr_ipv6                    = try(each.value.cidr_ipv6, null)
  referenced_security_group_id = try(each.value.referenced_security_group_id, null)
  prefix_list_id               = try(each.value.prefix_list_id, null)
}
