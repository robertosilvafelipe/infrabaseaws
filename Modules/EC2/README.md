# Módulo EC2 (AWS)

## Recursos suportados
- Instância EC2 (AMI via filtro — padrão: Amazon Linux 2023 x86_64).
- **Key pair**: usa um existente (`key_name`) ou cria a partir de `public_key_path` (`create_key_pair = true`).
- **Security Group**: usa SG(s) existente(s) (`security_group_ids`) ou cria um SG gerenciado (`create_security_group = true`) com regras simples:
  - `allow_ssh_from_cidrs` (lista de CIDRs)
  - `allow_http` (porta 80)
  - `allow_icmp`

## Variáveis mínimas
- `subnet_id`, `vpc_id`

## Saídas
- `instance_id`, `public_ip`, `private_ip`, `public_dns`, `security_group_id` (se criado), `key_name_in_use`

## Boas práticas
- Sem nomes fixos; tudo deriva de `name_prefix`/`tags`.
- Flexibilidade para ambientes: reuso de SG e key, ou criação automática.

