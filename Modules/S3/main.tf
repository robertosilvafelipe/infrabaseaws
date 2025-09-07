terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws    = { source = "hashicorp/aws" }
    random = { source = "hashicorp/random" }
  }
}

locals {
  base_tags = merge(
    { ManagedBy = "Terraform", Module = "s3" },
    var.tags
  )
}

# Nome do bucket: usa bucket_name fixo se fornecido;
# caso contrário, bucket_name_prefix + sufixo aleatório.
resource "random_string" "suffix" {
  count   = var.bucket_name == null ? 1 : 0
  length  = 6
  upper   = false
  special = false
}

locals {
  computed_bucket_name = coalesce(
    var.bucket_name,
    var.bucket_name_prefix != null ? "${var.bucket_name_prefix}-${random_string.suffix[0].result}" : null
  )
}

# Validação leve para garantir que temos um nome
# (Terraform não permite 'precondition' fora do resource, então validamos via null check no resource)
resource "aws_s3_bucket" "this" {
  bucket        = local.computed_bucket_name
  force_destroy = var.force_destroy

  tags = merge(local.base_tags, { Name = local.computed_bucket_name })

  lifecycle {
    precondition {
      condition     = local.computed_bucket_name != null
      error_message = "Defina bucket_name OU bucket_name_prefix."
    }
  }
}

# Ownership/ACLs (recomendado: BucketOwnerEnforced desativa ACLs)
resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    object_ownership = var.object_ownership
  }
}

# Bloqueio de acesso público
resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = var.block_public_acls
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = var.ignore_public_acls
  restrict_public_buckets = var.restrict_public_buckets
}

# Versionamento (opcional)
resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

# Criptografia em repouso
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.sse_algorithm
      kms_master_key_id = var.sse_algorithm == "aws:kms" ? var.kms_key_id : null
    }
    bucket_key_enabled = var.sse_algorithm == "aws:kms" ? true : null
  }
}

# Logging (opcional)
resource "aws_s3_bucket_logging" "this" {
  count  = var.logging != null ? 1 : 0
  bucket = aws_s3_bucket.this.id

  target_bucket = var.logging.target_bucket
  target_prefix = try(var.logging.target_prefix, null)
}

# CORS (opcional)
resource "aws_s3_bucket_cors_configuration" "this" {
  count  = length(var.cors_rules) > 0 ? 1 : 0
  bucket = aws_s3_bucket.this.id

  dynamic "cors_rule" {
    for_each = var.cors_rules
    content {
      id              = try(cors_rule.value.id, null)
      allowed_methods = cors_rule.value.allowed_methods
      allowed_origins = cors_rule.value.allowed_origins
      allowed_headers = try(cors_rule.value.allowed_headers, null)
      expose_headers  = try(cors_rule.value.expose_headers, null)
      max_age_seconds = try(cors_rule.value.max_age_seconds, null)
    }
  }
}

# Lifecycle rules (opcional)
# Lifecycle rules (opcional)
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  count  = length(var.lifecycle_rules) > 0 ? 1 : 0
  bucket = aws_s3_bucket.this.id

  dynamic "rule" {
    for_each = var.lifecycle_rules
    content {
      id     = try(rule.value.id, null)
      status = rule.value.enabled ? "Enabled" : "Disabled"

      # -----------------------------
      # CASO 1: filter fornecido pelo usuário (prefix/tags)
      # -----------------------------
      dynamic "filter" {
        for_each = try(rule.value.filter, null) != null ? [rule.value.filter] : []
        content {
          prefix = try(filter.value.prefix, null)

          # AND com 'tags' dentro de filter (opcional)
          dynamic "and" {
            for_each = try(filter.value.tags, null) != null ? [1] : []
            content {
              prefix = try(filter.value.prefix, null)
              tags   = filter.value.tags
            }
          }
        }
      }

      # -----------------------------
      # CASO 2: usuário passou apenas 'tags' soltas (sem filter)
      # cria um filter { tags = ... }
      # -----------------------------
      dynamic "filter" {
        for_each = (try(rule.value.filter, null) == null && try(rule.value.tags, null) != null) ? [1] : []
        content {
          tags = rule.value.tags
        }
      }

      # Se quiser suportar o legado 'prefix' solto:
      # (se não houver filter e houver prefix "legado", convertemos para filter.prefix)
      dynamic "filter" {
        for_each = (try(rule.value.filter, null) == null && try(rule.value.prefix, null) != null) ? [1] : []
        content {
          prefix = rule.value.prefix
        }
      }

      # Abort multipart uploads
      dynamic "abort_incomplete_multipart_upload" {
        for_each = try(rule.value.abort_incomplete_multipart_upload_days, null) != null ? [1] : []
        content {
          days_after_initiation = rule.value.abort_incomplete_multipart_upload_days
        }
      }

      # Expiração de versões atuais
      dynamic "expiration" {
        for_each = try(rule.value.expiration_days, null) != null ? [1] : []
        content {
          days = rule.value.expiration_days
        }
      }

      # Expiração de versões não correntes
      dynamic "noncurrent_version_expiration" {
        for_each = try(rule.value.noncurrent_version_expiration_days, null) != null ? [1] : []
        content {
          noncurrent_days = rule.value.noncurrent_version_expiration_days
        }
      }

      # Transições (versão atual)
      dynamic "transition" {
        for_each = try(rule.value.transitions, [])
        content {
          days          = transition.value.days
          storage_class = transition.value.storage_class
        }
      }

      # Transições (versões não correntes)
      dynamic "noncurrent_version_transition" {
        for_each = try(rule.value.noncurrent_version_transitions, [])
        content {
          noncurrent_days = noncurrent_version_transition.value.noncurrent_days
          storage_class   = noncurrent_version_transition.value.storage_class
        }
      }
    }
  }
}


# Bucket policy (opcional, string JSON)
#resource "aws_s3_bucket_policy" "this" {
#  count  = length(trimspace(try(var.bucket_policy_json, ""))) > 0 ? 1 : 0
#  bucket = aws_s3_bucket.this.id
#  policy = var.bucket_policy_json
#}

