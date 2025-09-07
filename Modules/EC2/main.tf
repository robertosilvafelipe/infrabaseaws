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
      Module    = "ec2"
    },
    var.tags
  )
}

# ---------- AMI ---------- #
data "aws_ami" "this" {
  most_recent = var.ami_most_recent
  owners      = var.ami_owners

  dynamic "filter" {
    for_each = var.ami_filters
    content {
      name   = filter.value.name
      values = filter.value.values
    }
  }
}

# ---------- Key Pair ---------- #
resource "aws_key_pair" "this" {
  count      = var.create_key_pair ? 1 : 0
  key_name   = "${var.name_prefix}-key"
  public_key = file("C:/Users/rober/.ssh/id_ed25519v2.pub")
  tags       = merge(local.base_tags, { Name = "${var.name_prefix}-key" })
}

locals {
  key_name_in_use = var.create_key_pair ? aws_key_pair.this[0].key_name : var.key_name
}

# ---------- Security Group (opcional gerenciado) ---------- #
resource "aws_security_group" "this" {
  count       = var.create_security_group ? 1 : 0
  name        = "${var.name_prefix}-sg"
  description = "SG gerenciado para ${var.name_prefix}"
  vpc_id      = var.vpc_id
  tags        = merge(local.base_tags, { Name = "${var.name_prefix}-sg" })
}

# SSH #
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each          = var.create_security_group ? toset(var.allow_ssh_from_cidrs) : []
  security_group_id = aws_security_group.this[0].id
  description       = "SSH"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = each.value
}


# HTTP opcional
resource "aws_vpc_security_group_ingress_rule" "http" {
  count             = var.create_security_group && var.allow_http ? 1 : 0
  security_group_id = aws_security_group.this[0].id
  description       = "HTTP"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

# ICMP opcional
resource "aws_vpc_security_group_ingress_rule" "icmp" {
  count             = var.create_security_group && var.allow_icmp ? 1 : 0
  security_group_id = aws_security_group.this[0].id
  description       = "ICMP"
  ip_protocol       = "icmp"
  from_port         = -1
  to_port           = -1
  cidr_ipv4         = "0.0.0.0/0"
}

# Egress all
resource "aws_vpc_security_group_egress_rule" "all" {
  count             = var.create_security_group ? 1 : 0
  security_group_id = aws_security_group.this[0].id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# ---------- EC2 ---------- #
resource "aws_instance" "this" {
  ami                         = var.ami_id != null ? var.ami_id : data.aws_ami.this.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = var.create_security_group ? [aws_security_group.this[0].id] : var.security_group_ids
  key_name                    = local.key_name_in_use
  associate_public_ip_address = var.associate_public_ip
  tags                        = merge(local.base_tags, { Name = "${var.name_prefix}" })
}
