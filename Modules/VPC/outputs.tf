output "vpc_id" {
  description = "ID da VPC"
  value       = aws_vpc.vpc.id
}

output "vpc_arn" {
  description = "ARN da VPC"
  value       = aws_vpc.vpc.arn
}

output "vpc_cidr" {
  description = "CIDR da VPC"
  value       = var.vpc_cidr
}

output "internet_gateway_id" {
  description = "ID do Internet Gateway (nulo se não criado)"
  value       = try(aws_internet_gateway.igw[0].id, null)
}

output "public_subnet_ids" {
  description = "IDs das subnets públicas"
  value       = [for s in aws_subnet.public : s.id]
}

output "public_subnet_arns" {
  description = "ARNs das subnets públicas"
  value       = [for s in aws_subnet.public : s.arn]
}

output "public_route_table_id" {
  description = "ID da route table pública"
  value       = aws_route_table.public.id
}

output "azs_used" {
  description = "Lista de AZs realmente utilizadas para as subnets públicas"
  value       = [for i in sort(keys(aws_subnet.public)) : aws_subnet.public[i].availability_zone]
}
