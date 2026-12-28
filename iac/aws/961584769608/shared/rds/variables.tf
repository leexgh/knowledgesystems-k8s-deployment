variable "AWS_PROFILE" {
  description = "AWS cli profile"
  type        = string
  ephemeral   = true
  default     = "default"
}

variable "AWS_REGION" {
  description = "AWS cli region"
  type        = string
  default     = "us-east-1"
}

variable "AWS_DEFAULT_TAGS" {
  description = "Set of default tags that get added to all resources"
  type        = map(string)
  default = {
    cdsi-owner = "nasirz1@mskcc.org"
    cdsi-app   = "cbioportal"
    cdsi-team  = "data-visualization"
  }
}

variable "VPC_ID" {
  description = "VPC id for the database security group"
  type        = string
  default     = "vpc-0640de55bef71ba05"
}

variable "SUBNET_IDS" {
  description = "Subnet IDs the database can be placed in"
  type        = list(string)
  default     = ["subnet-0be2c140b82ed6856", "subnet-038e191c3e2a0047a", "subnet-0c565db337203fdbf", "subnet-0f07bd7df8ea25321"]
}

variable "SNAPSHOT_IDENTIFIER" {
  description = "ARN of a DB snapshot to restore from when creating the instance. Changing it to another snapshot replaces the instance."
  type        = string
  default     = null
}

variable "DB_MASTER_USERNAME" {
  description = "Master username for the DB instance"
  type        = string
  default     = "admin"
}

variable "DB_MASTER_PASSWORD" {
  description = "Master password. Required on every run, but only sent to RDS on creation or when DB_MASTER_PASSWORD_VERSION changes. Never stored in state."
  type        = string
  sensitive   = true
  ephemeral   = true

  validation {
    condition     = can(regex("^[!-~]{8,41}$", var.DB_MASTER_PASSWORD)) && !can(regex("[/@\"]", var.DB_MASTER_PASSWORD))
    error_message = "Use 8 to 41 printable ASCII characters without spaces, slashes, @ or double quotes."
  }
}

variable "DB_MASTER_PASSWORD_VERSION" {
  description = "Version number to update when the master password changes."
  type        = number
  default     = 1
}

variable "DB_INSTANCE_IDENTIFIER" {
  description = "RDS DB instance identifier"
  type        = string
  default     = "keycloak-db-blue"
}

variable "DB_ENGINE_VERSION" {
  description = "MySQL major version. RDS picks the minor version and upgrades it automatically."
  type        = string
  default     = "8.4"
}

variable "DB_INSTANCE_CLASS" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.medium"
}

variable "ALLOCATED_STORAGE" {
  description = "Initial storage allocation in GiB"
  type        = number
  default     = 100
}

variable "STORAGE_TYPE" {
  description = "RDS storage type"
  type        = string
  default     = "gp3"
}
