resource "aws_secretsmanager_secret" "msk_cbioportal_redis_creds" {
  name                    = "user-msk-cbioportal-redis-creds"
  description             = "Passwords for the MSK cBioPortal session and persistence Redis deployments."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

ephemeral "random_password" "msk_cbioportal_redis" {
  for_each = toset(["session-password", "persistence-password"])
  length   = 48
  special  = false
}

resource "aws_secretsmanager_secret_version" "msk_cbioportal_redis_creds" {
  secret_id = aws_secretsmanager_secret.msk_cbioportal_redis_creds.id
  secret_string_wo = jsonencode({
    for key, password in ephemeral.random_password.msk_cbioportal_redis : key => password.result
  })
  secret_string_wo_version = 1
}
