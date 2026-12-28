variable "CLUSTER_NAME" {
  description = "AWS eks cluster name"
  type        = string
}

variable "AWS_REGION" {
  description = "AWS cli region"
  type        = string
}

variable "EXTERNAL_SECRETS_PREFIX" {
  description = "Name prefix of the Secrets Manager secrets that External Secrets Operator can read. Must start with user."
  type        = string
  default     = "user-"
}
