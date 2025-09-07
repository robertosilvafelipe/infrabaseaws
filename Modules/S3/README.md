# Módulo S3 (AWS)

Cria um **bucket S3** com boas práticas:
- **Privado por padrão** (Public Access Block ligado).
- **Criptografia** SSE-S3 (AES-256) por padrão; opcional SSE-KMS.
- **Versionamento** opcional.
- **Lifecycle rules** opcionais (expiração/transição).
- **Bucket policy** opcional (JSON).
- **Server access logging** opcional (aponta para outro bucket).
- Sem nomes fixos: aceita `bucket_name` (fixo) ou gera a partir de `bucket_name_prefix` + sufixo aleatório.

> **Observação**: o nome do bucket S3 é globalmente único. Se você quiser um nome fixo, use `bucket_name`. Caso contrário, use `bucket_name_prefix` que o módulo adiciona um sufixo aleatório.

## Exemplo 1 — Bucket básico (padrões seguros)
```hcl
module "s3_logs" {
  source = "./Modules/S3"

  bucket_name_prefix = "${var.project_name}-logs"
  enable_versioning  = true
  tags = {
    Project = var.project_name
    Env     = "dev"
  }
}
