ephemeral "random_password" "oncokb-internal-db-pw" {
  length           = 16
  override_special = "!#$%^&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "oncokb-internal-db-pw" {
  name        = "user-oncokb-internal-db-pw"
  description = "RDS master password for oncokb-internal-db"
}

resource "aws_secretsmanager_secret_version" "oncokb-internal-db-pw" {
  secret_id     = aws_secretsmanager_secret.oncokb-internal-db-pw.id
  secret_string_wo = ephemeral.random_password.oncokb-internal-db-pw.result
  secret_string_wo_version = var.ONCOKB_INTERNAL_DB_PW_VER
}
