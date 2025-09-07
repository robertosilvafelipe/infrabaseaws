# 🚀 AWS Terraform Lab

Este projeto provisiona uma **infraestrutura básica de laboratório** na AWS utilizando **Terraform**.  
O objetivo é treinar boas práticas de IaC (Infrastructure as Code) com organização em **módulos reutilizáveis**.

---

## 📂 Estrutura do Projeto

```
AWS/
├─ envs/
│  └─ dev/
│     └─ terraform.tfvars       # Variáveis específicas do ambiente de desenvolvimento
│
├─ Modules/
│  ├─ EC2/                      # Módulo para criação de instâncias EC2
│  ├─ SG/                       # Módulo para criação de Security Groups reutilizáveis
│  ├─ VPC/                      # Módulo para criação de VPCs (subnets públicas/privadas, rotas, NAT opcional)
│  └─ S3/                       # Módulo para criação de buckets S3
│
├─ main.tf                      # Orquestração dos módulos (VPCs, EC2s, S3)
├─ variables.tf                 # Variáveis globais e flags de habilitação de módulos
├─ outputs.tf                   # Saídas globais (IPs, IDs, buckets)
├─ providers.tf                 # Configuração do provider AWS
├─ versions.tf                  # Versão do Terraform e providers
└─ .gitignore                   # Ignora arquivos sensíveis/temporários (tfstate, .terraform, tfplan)
```

---

## 🌐 Infraestrutura Provisionada

- **VPCs (A e B)**  
  - CIDRs distintos (ex.: `10.10.0.0/16` e `10.20.0.0/16`)  
  - Subnets **públicas e privadas**  
  - Internet Gateway para as públicas  
  - NAT Gateway opcional para privadas (desabilitado por padrão no laboratório)

- **Instâncias EC2 (A e B)**  
  - Cada uma em uma VPC  
  - Podem ser criadas em subnet pública (com IP público) ou privada (sem IP público)  
  - AMI Amazon Linux 2023 (fixada para `us-east-1`)  
  - Tipo `t2.micro` (Free Tier)  

- **Security Groups**  
  - SSH permitido apenas do IP do usuário  
  - ICMP liberado (para ping/testes)  
  - HTTP opcional (porta 80)

- **Buckets S3**  
  - `s3_logs`: bucket para armazenar access logs  
  - `s3_data`: bucket de dados com versionamento + lifecycle rules (transição para IA/Glacier) e logging apontando para `s3_logs`

> Todos os módulos podem ser habilitados/desabilitados via flags (`enable_vpc_a`, `enable_ec2_b`, `enable_s3_logs`, etc.).

---

## 🔧 Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.6.0`  
- [AWS CLI](https://aws.amazon.com/cli/) configurado (`aws configure`)  
- Chave SSH pública gerada (ex.: `~/.ssh/id_ed25519.pub`)  
- Token/credenciais válidas para sua conta AWS

---

## ▶️ Como usar

1. **Configure as variáveis no arquivo `envs/dev/terraform.tfvars`:**
   ```hcl
   project_name = "lab-aws"

   aws_region    = "us-east-1"
   instance_type = "t2.micro"
   ami_id        = "ami-00ca32bbc84273381" # Amazon Linux 2023 em us-east-1

   vpc_a_cidr = "10.10.0.0/16"
   vpc_b_cidr = "10.20.0.0/16"

   # Flags de criação
   enable_vpc_a   = true
   enable_vpc_b   = true
   enable_ec2_a   = true
   enable_ec2_b   = false   # desliga EC2 B
   enable_s3_logs = true
   enable_s3_data = true

   # S3 globais
   s3_enable_versioning = true
   s3_sse_algorithm     = "AES256"

   tags = {
     ManagedBy = "Terraform"
     Owner     = "Felipe"
     Env       = "dev"
   }
   ```

2. **Inicialize o Terraform:**
   ```bash
   terraform init
   ```

3. **Valide e formate os arquivos:**
   ```bash
   terraform fmt -recursive
   terraform validate
   ```

4. **Gere e aplique o plano:**
   ```bash
   terraform plan -var-file envs/dev/terraform.tfvars -out tfplan
   terraform apply "tfplan"
   ```

---

## 📤 Próximos Passos

- Criar módulo de **VPC Peering** para comunicação privada entre VPC A e VPC B  
- Configurar **Remote Backend** (S3 + DynamoDB) para state remoto  
- Testar instâncias em subnets privadas com **NAT Gateway** ou **bastion host**  
- Adicionar exemplos de **bucket policies** para S3  

---

## 📝 Licença

Este projeto é para fins de estudo/laboratório.  
Use por sua conta e risco 😉.
