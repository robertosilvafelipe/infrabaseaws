
# `Modules/S3/variables.tf`

variable "bucket_name" {
  description = "Nome fixo do bucket (único global). Se definido, tem prioridade sobre bucket_name_prefix."
  type        = string
  default     = null
}

variable "bucket_name_prefix" {
  description = "Prefixo para gerar nome do bucket com sufixo aleatório quando bucket_name não for definido."
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Força destruir mesmo se o bucket contiver objetos (use com cuidado; bom para laboratório)."
  type        = bool
  default     = false
}

# Public Access Block (padrão: tudo ligado, bucket privado)
variable "block_public_acls" {
  type        = bool
  default     = true
  description = "Bloqueia ACLs públicas"
}

variable "block_public_policy" {
  type        = bool
  default     = true
  description = "Bloqueia políticas públicas"
}

variable "ignore_public_acls" {
  type        = bool
  default     = true
  description = "Ignora ACLs públicas"
}

variable "restrict_public_buckets" {
  type        = bool
  default     = true
  description = "Restringe buckets públicos"
}

# Criptografia
variable "sse_algorithm" {
  description = "Algoritmo de criptografia em repouso: AES256 (padrão) ou aws:kms"
  type        = string
  default     = "AES256"
  validation {
    condition     = contains(["AES256", "aws:kms"], var.sse_algorithm)
    error_message = "sse_algorithm deve ser 'AES256' ou 'aws:kms'."
  }
}

variable "kms_key_id" {
  description = "KMS Key ID/ARN quando sse_algorithm = aws:kms"
  type        = string
  default     = null
}

# Versionamento
variable "enable_versioning" {
  description = "Habilita versionamento no bucket"
  type        = bool
  default     = false
}

# Bucket policy (opcional)
#variable "bucket_policy_json" {
#  description = "Policy do bucket em JSON (string). Será aplicada se não for null/empty."
#  type        = string
#  default     = null
#}

# Lifecycle rules (opcional) — lista de objetos
variable "lifecycle_rules" {
  description = "Lista de regras de ciclo de vida para o bucket."
  type = list(object({
    id      = optional(string, null)
    enabled = bool
    prefix  = optional(string, null) # legado; prefira filter
    filter = optional(object({
      prefix = optional(string, null)
      tags   = optional(map(string), null)
    }), null)
    abort_incomplete_multipart_upload_days = optional(number, null)
    expiration_days                        = optional(number, null)
    noncurrent_version_expiration_days     = optional(number, null)
    transitions = optional(list(object({
      days          = number
      storage_class = string
    })), [])
    noncurrent_version_transitions = optional(list(object({
      noncurrent_days = number
      storage_class   = string
    })), [])
    tags = optional(map(string), null)
  }))
  default = []
}

# Logging (opcional)
variable "logging" {
  description = "Config de server access logging: { target_bucket, target_prefix }"
  type = object({
    target_bucket = string
    target_prefix = optional(string, null)
  })
  default = null
}

# CORS (opcional)
variable "cors_rules" {
  description = "Regras CORS para o bucket."
  type = list(object({
    id              = optional(string, null)
    allowed_methods = list(string)
    allowed_origins = list(string)
    allowed_headers = optional(list(string), [])
    expose_headers  = optional(list(string), [])
    max_age_seconds = optional(number, null)
  }))
  default = []
}

# Ownership (padrão: desativa ACLs)
variable "object_ownership" {
  description = "Controle de propriedade do bucket. Padrão: BucketOwnerEnforced (ACLs desativadas)."
  type        = string
  default     = "BucketOwnerEnforced"
  validation {
    condition     = contains(["BucketOwnerEnforced", "BucketOwnerPreferred", "ObjectWriter"], var.object_ownership)
    error_message = "object_ownership deve ser BucketOwnerEnforced, BucketOwnerPreferred ou ObjectWriter."
  }
}

variable "tags" {
  description = "Tags adicionais aplicadas ao bucket e recursos associados."
  type        = map(string)
  default     = {}
}
