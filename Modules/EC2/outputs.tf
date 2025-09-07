output "instance_id" {
  description = "ID da instância"
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "IP público da instância (se associado)"
  value       = aws_instance.this.public_ip
}

output "private_ip" {
  description = "IP privado da instância"
  value       = aws_instance.this.private_ip
}

output "public_dns" {
  description = "DNS público"
  value       = aws_instance.this.public_dns
}

output "security_group_id" {
  description = "ID do SG criado pelo módulo (nulo se não criado)"
  value       = try(aws_security_group.this[0].id, null)
}

output "key_name_in_use" {
  description = "Nome do key pair usado"
  value       = local.key_name_in_use
}
