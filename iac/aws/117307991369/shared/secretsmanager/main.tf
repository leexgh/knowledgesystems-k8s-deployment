ephemeral "random_password" "oncokb-prod-db-pw" {
  length           = 16
  override_special = "!#$%^&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "oncokb-prod-db-pw" {
  name        = "user-oncokb-prod-db-pw"
  description = "RDS master password for oncokb-prod-db"
}

resource "aws_secretsmanager_secret_version" "oncokb-prod-db-pw" {
  secret_id                = aws_secretsmanager_secret.oncokb-prod-db-pw.id
  secret_string_wo         = ephemeral.random_password.oncokb-prod-db-pw.result
  secret_string_wo_version = var.ONCOKB_PROD_DB_PW_VER
}
