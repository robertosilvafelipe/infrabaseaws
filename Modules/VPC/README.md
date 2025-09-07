# Módulo VPC (AWS)

Este módulo cria uma VPC na AWS com as seguintes características:

- **DNS habilitado** (por padrão)
- **Subnets públicas**: podem ser definidas explicitamente ou geradas automaticamente
- **Internet Gateway**: opcional (por padrão, é criado)
- **Route Table pública**: criada automaticamente com rota `0.0.0.0/0` quando o Internet Gateway é criado

## Como declarar subnets públicas

### 1. Definição Explícita (Recomendado para controle total)

```hcl
public_subnet_cidrs = ["10.10.1.0/24", "10.10.2.0/24"]
public_subnet_azs   = ["sa-east-1a", "sa-east-1c"] # Opcional; se omitido, o módulo seleciona as AZs automaticamente
```

### 2. Geração Automática

```hcl
public_subnet_count   = 2
public_subnet_newbits = 8   # Exemplo: /16 -> /24
# AZs opcionais; se omitidas, o módulo usa as primeiras N AZs disponíveis
```

> **Nota:** Se `public_subnet_cidrs` for fornecido, ele terá prioridade sobre a geração automática.

---

## Variáveis mínimas necessárias

- `vpc_cidr` (exemplo: `"10.10.0.0/16"`)

## Principais saídas

- `vpc_id`
- `vpc_arn`
- `vpc_cidr`
- `public_subnet_ids`
- `public_subnet_arns`
- `public_route_table_id`
- `internet_gateway_id`
- `azs_used`
