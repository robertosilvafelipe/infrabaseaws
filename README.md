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
│  └─ VPC/                      # Módulo para criação de VPCs com subnets e rotas
│
├─ main.tf                      # Orquestração dos módulos (VPC A, VPC B, EC2 A, EC2 B)
├─ variables.tf                 # Variáveis globais
├─ outputs.tf                   # Saídas globais
├─ providers.tf                 # Configuração do provider AWS
├─ versions.tf                  # Versão do Terraform e providers
├─ terraform.tfstate            # Arquivo de estado (local)
├─ terraform.tfstate.backup     # Backup do estado
└─ tfplan                       # Último plano gerado
```

---

## 🌐 Infraestrutura Provisionada

- **2 VPCs distintas**  
  - Cada uma com **subnet pública**  
  - Sem overlap de CIDRs (ex.: `10.10.0.0/16` e `10.20.0.0/16`)  
  - Internet Gateway e rota padrão para acesso externo

- **2 EC2 Instances**  
  - Cada instância em uma VPC diferente  
  - Associadas a subnets públicas  
  - IP público habilitado para acesso SSH/HTTP  
  - AMI Amazon Linux 2023 (fixada para `us-east-1`)  
  - Tipo `t2.micro` (Free Tier)  

- **Security Groups**  
  - SSH permitido apenas do IP do usuário  
  - ICMP liberado (para teste de ping)  
  - HTTP opcional (porta 80)

> Próximo passo: implementar **VPC Peering** para comunicação **privada** entre as duas EC2.

---

## 🔧 Pré-requisitos

- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.6.0`  
- [AWS CLI](https://aws.amazon.com/cli/) configurado (`aws configure`)  
- Chave SSH pública gerada (ex.: `~/.ssh/id_ed25519.pub`)  

---

## ▶️ Como usar

1. **Configure as variáveis no arquivo `envs/dev/terraform.tfvars`:**
   ```hcl
   aws_region    = "us-east-1"
   instance_type = "t2.micro"
   ami_id        = "ami-00ca32bbc84273381" # Amazon Linux 2023 em us-east-1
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

- Criar módulo de **VPC Peering** e atualizar rotas  
- Configurar **Remote Backend** (S3 + DynamoDB) para state remoto  
- Adicionar **outputs** para conexão privada entre EC2s  
- Publicar no **GitHub** com versionamento de módulos  

---

## 📝 Licença

Este projeto é para fins de estudo/laboratório.  
Use por sua conta e risco 😉.
