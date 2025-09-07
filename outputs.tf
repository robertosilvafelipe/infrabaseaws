output "vpc_a_id" {
  description = "ID da VPC A"
  value       = module.vpc_a.vpc_id
}

output "vpc_a_public_subnet_ids" {
  description = "Subnets públicas da VPC A"
  value       = module.vpc_a.public_subnet_ids
}

output "vpc_a_rt_public" {
  description = "Route table pública da VPC A"
  value       = module.vpc_a.public_route_table_id
}

output "vpc_b_id" {
  description = "ID da VPC B"
  value       = module.vpc_b.vpc_id
}

output "vpc_b_public_subnet_ids" {
  description = "Subnets públicas da VPC B"
  value       = module.vpc_b.public_subnet_ids
}

output "vpc_b_rt_public" {
  description = "Route table pública da VPC B"
  value       = module.vpc_b.public_route_table_id
}

output "ec2_a_public_ip" {
  description = "Endereço IP público da instância EC2 A"
  value       = module.ec2_a.public_ip
}

output "ec2_b_public_ip" {
  description = "Endereço IP público da instância EC2 B"
  value       = module.ec2_b.public_ip
}

output "s3_logs_bucket_name" {
  description = "Nome do bucket de logs"
  value       = module.s3_logs.bucket_name
}

output "s3_data_bucket_name" {
  description = "Nome do bucket de dados"
  value       = module.s3_data.bucket_name
}
