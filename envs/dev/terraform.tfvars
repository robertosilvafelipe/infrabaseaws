project_name  = "lab-aws"
aws_region    = "us-east-1"
aws_profile   = "default"
instance_type = "t2.micro"
ami_id        = "ami-00ca32bbc84273381" # Amazon Linux 2023 (2025-08-18 build) em us-east-1


tags = {
  Environment = "dev"
  Owner       = "Felipe"
  ManagedBy   = "Terraform"
}

# CIDRs distintos (sem overlap)
vpc_a_cidr = "10.10.0.0/16"
vpc_b_cidr = "10.20.0.0/16"

# Subnets via geração automática (1 por VPC, /24)
vpc_a_public_subnet_count   = 1
vpc_a_public_subnet_newbits = 8
vpc_a_public_subnet_cidrs   = null
vpc_a_public_subnet_azs     = ["us-east-1a"]

vpc_b_public_subnet_count   = 1
vpc_b_public_subnet_newbits = 8
vpc_b_public_subnet_cidrs   = null
vpc_b_public_subnet_azs     = ["us-east-1b"]

create_internet_gateway = true
map_public_ip_on_launch = true

# Configuração do módulo S3
s3_enable_versioning = true
s3_sse_algorithm     = "AES256"
# s3_kms_key_id     = "arn:aws:kms:us-east-1:111122223333:key/xxxx-xxxx" # se usar KMS

# Habilitações
enable_vpc_a   = true
enable_vpc_b   = true
enable_ec2_a   = true
enable_ec2_b   = true # <- desliga EC2 B
enable_s3_logs = true
enable_s3_data = true

# permita SSH só do seu IP
allow_ssh_from_cidrs = ["0.0.0.0/0"]

#aws ec2 describe-images --owners 137112412989 --filters "Name=name,Values=al2023-ami-*x86_64*" --region us-east-1 --query "Images[*].{ID:ImageId,Name:Name}" --output table
#aws ec2 describe-instance-type-offerings --location-type availability-zone --filters Name=instance-type,Values=t2.micro --region us-east-1 --query "InstanceTypeOfferings[*].Location" --output table
#aws ec2 describe-subnets --subnet-ids subnet-07f3e9e8dff415b63 --region us-east-1 --query "Subnets[*].AvailabilityZone"
