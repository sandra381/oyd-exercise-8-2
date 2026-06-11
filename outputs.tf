output "ci_runner_role_arn" {
  description = "ARN del rol IAM que usa GitHub Actions para autenticarse via OIDC."
  value       = aws_iam_role.ci_runner.arn
}

output "db_password_secret_arn" {
  description = "ARN del secreto en Secrets Manager que contiene la contraseña de la base de datos."
  value       = aws_secretsmanager_secret.db_password.arn
}