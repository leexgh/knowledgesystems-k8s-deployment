output "rds_master_password_secret_arn" {
  description = "ARN of the RDS master password secret"
  value       = aws_secretsmanager_secret.oncokb-internal-db-pw.arn
}

output "rds_master_password_secret_name" {
  description = "Name of the RDS master password secret"
  value       = aws_secretsmanager_secret.oncokb-internal-db-pw.name
}
