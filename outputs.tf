output "vpc_a_id" {
  description = "ID da VPC A"
  value       = var.enable_vpc_a ? module.vpc_a[0].vpc_id : null
}

output "vpc_a_public_subnet_ids" {
  description = "Subnets públicas da VPC A"
  value       = var.enable_vpc_b ? module.vpc_b[0].vpc_id : null
}

output "vpc_a_rt_public" {
  description = "Route table pública da VPC A"
  value       = var.enable_vpc_a ? module.vpc_a[0].public_route_table_id : null
}

output "vpc_b_id" {
  description = "ID da VPC B"
  value       = var.enable_vpc_b ? module.vpc_b[0].vpc_id : null
}

output "vpc_b_public_subnet_ids" {
  description = "Subnets públicas da VPC B"
  value       = var.enable_vpc_b ? module.vpc_b[0].public_subnet_ids : []
}

output "vpc_b_rt_public" {
  description = "Route table pública da VPC B"
  value       = var.enable_vpc_b ? module.vpc_b[0].public_route_table_id : null
}

output "ec2_a_public_ip" {
  description = "Endereço IP público da instância EC2 A"
  value       = (var.enable_ec2_a && var.enable_vpc_a) ? try(module.ec2_a[0].public_ip, null) : null
}

output "ec2_b_public_ip" {
  description = "IP público da EC2 B (se criada)"
  value       = (var.enable_vpc_b && var.enable_ec2_b) ? try(module.ec2_b[0].public_ip, null) : null
}


output "s3_logs_bucket_name" {
  description = "Nome do bucket de logs"
  value       = var.enable_s3_logs ? module.s3_logs[0].bucket_name : null
}

output "s3_data_bucket_name" {
  description = "Nome do bucket de dados"
  value       = var.enable_s3_data ? module.s3_data[0].bucket_name : null
}
