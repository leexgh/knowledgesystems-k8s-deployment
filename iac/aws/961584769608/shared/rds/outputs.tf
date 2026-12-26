output "keycloak_db_security_group_id" {
  description = "Security group of the Keycloak database. Clusters add their own ingress rules to it."
  value       = aws_security_group.keycloak_db.id
}

output "keycloak_db_address" {
  description = "Hostname of the Keycloak database"
  value       = aws_db_instance.keycloak_db.address
}
