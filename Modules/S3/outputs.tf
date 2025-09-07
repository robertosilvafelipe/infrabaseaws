output "bucket_id" {
  description = "ID do bucket (igual ao nome)"
  value       = aws_s3_bucket.this.id
}

output "bucket_arn" {
  description = "ARN do bucket"
  value       = aws_s3_bucket.this.arn
}

output "bucket_name" {
  description = "Nome do bucket"
  value       = aws_s3_bucket.this.bucket
}

output "versioning_status" {
  description = "Status do versionamento (Enabled/Suspended)"
  value       = aws_s3_bucket_versioning.this.versioning_configuration[0].status
}

output "logging_target_bucket" {
  description = "Bucket de destino para server access logging (se configurado)"
  value       = try(aws_s3_bucket_logging.this[0].target_bucket, null)
}

output "logging_target_prefix" {
  description = "Prefixo de logging (se configurado)"
  value       = try(aws_s3_bucket_logging.this[0].target_prefix, null)
}
