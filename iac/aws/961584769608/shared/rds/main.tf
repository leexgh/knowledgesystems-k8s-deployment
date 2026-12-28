resource "aws_db_subnet_group" "keycloak_db" {
  name        = "${var.DB_INSTANCE_IDENTIFIER}-subnets"
  description = "Subnets for the Keycloak database."
  subnet_ids  = var.SUBNET_IDS
}

resource "aws_security_group" "keycloak_db" {
  name        = "${var.DB_INSTANCE_IDENTIFIER}-sg"
  description = "Access to the Keycloak database."
  vpc_id      = var.VPC_ID

  tags = {
    Name = "${var.DB_INSTANCE_IDENTIFIER}-sg"
  }
}

resource "aws_db_parameter_group" "keycloak_db" {
  name   = "${var.DB_INSTANCE_IDENTIFIER}-params"
  family = "mysql8.4"

  parameter {
    name  = "require_secure_transport"
    value = "1"
  }

  tags = {
    Name = "${var.DB_INSTANCE_IDENTIFIER}-params"
  }
}

resource "aws_db_instance" "keycloak_db" {
  identifier           = var.DB_INSTANCE_IDENTIFIER
  snapshot_identifier  = var.SNAPSHOT_IDENTIFIER
  engine               = "mysql"
  engine_version       = var.DB_ENGINE_VERSION
  instance_class       = var.DB_INSTANCE_CLASS
  username             = var.DB_MASTER_USERNAME
  password_wo          = var.DB_MASTER_PASSWORD
  password_wo_version  = var.DB_MASTER_PASSWORD_VERSION
  port                 = 3306
  parameter_group_name = aws_db_parameter_group.keycloak_db.name

  multi_az            = false
  publicly_accessible = false

  allocated_storage = var.ALLOCATED_STORAGE
  storage_type      = var.STORAGE_TYPE
  storage_encrypted = true

  db_subnet_group_name   = aws_db_subnet_group.keycloak_db.name
  vpc_security_group_ids = [aws_security_group.keycloak_db.id]

  backup_retention_period    = 7
  backup_window              = "06:14-06:44"
  maintenance_window         = "sun:07:24-sun:07:54"
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  deletion_protection        = true

  performance_insights_enabled = false
  skip_final_snapshot          = false
  final_snapshot_identifier    = "${var.DB_INSTANCE_IDENTIFIER}-final"

  tags = {
    Name            = var.DB_INSTANCE_IDENTIFIER
    "resource-name" = var.DB_INSTANCE_IDENTIFIER
    "cdsi-app"      = "keycloak"
  }
}
