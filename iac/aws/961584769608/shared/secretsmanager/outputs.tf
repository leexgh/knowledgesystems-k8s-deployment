output "argocd_github_app_secret_name" {
  description = "Name of the Argo CD GitHub App secret"
  value       = aws_secretsmanager_secret.argocd_github_app.name
}
