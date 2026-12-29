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

resource "aws_secretsmanager_secret" "keycloak_db_creds" {
  name                    = "user-keycloak-db-creds"
  description             = "Host, username and password Keycloak uses to connect to its database."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

ephemeral "random_password" "keycloak_db" {
  length  = 40
  special = false
}

resource "aws_secretsmanager_secret_version" "keycloak_db_creds" {
  secret_id = aws_secretsmanager_secret.keycloak_db_creds.id
  secret_string_wo = jsonencode({
    host     = var.KEYCLOAK_DB_HOST
    username = "keycloak_user"
    password = ephemeral.random_password.keycloak_db.result
  })
  # An increase also generates a new password, which then has to be set in MySQL.
  secret_string_wo_version = 4
}

resource "aws_secretsmanager_secret" "cbioportal_session_service_mongodb_creds" {
  name                    = "user-cbioportal-session-service-mongodb-creds"
  description             = "Credentials of the cBioPortal session service MongoDB."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

ephemeral "random_password" "cbioportal_session_service_mongodb" {
  for_each = toset(["root", "session-service"])
  length   = 48
  special  = false
}

resource "aws_secretsmanager_secret_version" "cbioportal_session_service_mongodb_creds" {
  secret_id = aws_secretsmanager_secret.cbioportal_session_service_mongodb_creds.id
  secret_string_wo = jsonencode({
    mongodb-root-password = ephemeral.random_password.cbioportal_session_service_mongodb["root"].result
    username              = "session_service"
    password              = ephemeral.random_password.cbioportal_session_service_mongodb["session-service"].result
    database              = "session_service"
  })
  secret_string_wo_version = 1
}

resource "aws_secretsmanager_secret" "cbioportal_session_service_user_creds" {
  name                    = "user-cbioportal-session-service-user-creds"
  description             = "Username and password cBioPortal uses to call the session service API."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

ephemeral "random_password" "cbioportal_session_service_user" {
  length  = 48
  special = false
}

resource "aws_secretsmanager_secret_version" "cbioportal_session_service_user_creds" {
  secret_id = aws_secretsmanager_secret.cbioportal_session_service_user_creds.id
  secret_string_wo = jsonencode({
    username = "session_service_user"
    password = ephemeral.random_password.cbioportal_session_service_user.result
  })
  secret_string_wo_version = 1
}

# Values are set manually in the AWS console. Expected JSON keys: host, username, password
resource "aws_secretsmanager_secret" "cbioportal_clickhouse_db_creds" {
  name                    = "user-cbioportal-clickhouse-db-creds"
  description             = "Host, username and password cBioPortal uses to connect to its ClickHouse database."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Value is set manually in the AWS console. Expected JSON key: token
resource "aws_secretsmanager_secret" "oncokb_public_api" {
  name                    = "user-oncokb-public-api"
  description             = "Token cBioPortal uses to call the public OncoKB API."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_secretsmanager_secret" "virtual_study_publisher_api" {
  name                    = "user-virtual-study-publisher-api"
  description             = "API key for publishing virtual studies in cBioPortal."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

ephemeral "random_password" "virtual_study_publisher_api" {
  length  = 48
  special = false
}

resource "aws_secretsmanager_secret_version" "virtual_study_publisher_api" {
  secret_id = aws_secretsmanager_secret.virtual_study_publisher_api.id
  secret_string_wo = jsonencode({
    api-key = ephemeral.random_password.virtual_study_publisher_api.result
  })
  secret_string_wo_version = 1
}

# Value is set manually in the AWS console. Expected JSON key: api-key
resource "aws_secretsmanager_secret" "bitly" {
  name                    = "user-bitly"
  description             = "API key cBioPortal uses to shorten URLs with Bitly."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Value is set manually in the AWS console. Expected JSON key: client-secret
resource "aws_secretsmanager_secret" "cbioportal_keycloak_client" {
  name                    = "user-cbioportal-keycloak-client"
  description             = "Client secret cBioPortal uses to authenticate with Keycloak."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Values are set manually. Expected JSON keys: local.key, local.crt (PEM)
resource "aws_secretsmanager_secret" "cbioportal_saml_cert" {
  name                    = "user-cbioportal-saml-cert"
  description             = "Private key and certificate cBioPortal uses to sign SAML requests to Keycloak."
  recovery_window_in_days = 30

  tags = {
    cluster-name = var.CLUSTER_NAME
  }

  lifecycle {
    prevent_destroy = true
  }
}
