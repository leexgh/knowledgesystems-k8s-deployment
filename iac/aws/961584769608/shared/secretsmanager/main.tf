# Expected JSON keys: appID, installationID, privateKey
resource "aws_secretsmanager_secret" "argocd_github_app" {
  name                    = "user-argocd-github-app"
  description             = "GitHub App credentials Argo CD uses to read repositories."
  recovery_window_in_days = 30

  lifecycle {
    prevent_destroy = true
  }
}
