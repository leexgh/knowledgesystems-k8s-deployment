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
    cdsi-owner = "luc2@mskcc.org"
    cdsi-app   = "oncokb"
    cdsi-team  = "oncokb"
  }
}

variable "VPC_ID" {
  description = "VPC id for the RDS instance"
  type        = string
  default     = "vpc-0bd556eb1ae6a9873"
}

variable "SUBNET_IDS" {
  description = "Protected subnets for the RDS subnet group"
  type        = list(string)
  default     = ["subnet-0fcf3a976c463764d", "subnet-035efef81a35ecd01", "subnet-0fd8f4c43212ce408", "subnet-00bf95c7730bfdd5d"]
}

variable "ALLOWED_IPV4_CIDRS" {
  description = "IPv4 CIDRs allowed to reach MySQL. Empty means the VPC CIDR."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "DB_INSTANCE_IDENTIFIER" {
  description = "RDS DB instance identifier"
  type        = string
  default     = "oncokb-prod-db"
}

variable "SNAPSHOT_IDENTIFIER" {
  description = "ARN of the DB snapshot the instance is restored from. Changing it replaces the instance."
  type        = string
  default     = "arn:aws:rds:us-east-1:117307991369:snapshot:oncokb-public-db-2026-12-20-local-copy-on-dec-23"
}

variable "DB_NAME" {
  description = "Initial database name. Leave null when restoring from a snapshot, which already contains its databases."
  type        = string
  default     = null
  nullable    = true
}

variable "DB_ENGINE" {
  description = "Database engine"
  type        = string
  default     = "mysql"
}

variable "DB_ENGINE_VERSION" {
  description = "Database engine version"
  type        = string
  default     = "8.4.9"
}

variable "DB_INSTANCE_CLASS" {
  description = "RDS instance class"
  type        = string
  default     = "db.t4g.xlarge"
}

variable "MASTER_USERNAME" {
  description = "Master username for the DB instance. Must match the snapshot's master username, which a restore can't change."
  type        = string
  default     = "admin"
}

variable "MASTER_PASSWORD_SECRET_NAME" {
  description = "Secrets Manager secret name that stores the DB master password"
  type        = string
  default     = "user-oncokb-prod-db-pw"
}

variable "PUBLICLY_ACCESSIBLE" {
  description = "Make the RDS instance publicly accessible"
  type        = bool
  default     = false
}

variable "ALLOCATED_STORAGE" {
  description = "Initial storage allocation in GiB"
  type        = number
  default     = 200
}

variable "MAX_ALLOCATED_STORAGE" {
  description = "Maximum autoscaled storage allocation in GiB"
  type        = number
  default     = 1000
}

variable "STORAGE_TYPE" {
  description = "RDS storage type"
  type        = string
  default     = "gp3"
}

variable "STORAGE_ENCRYPTED" {
  description = "Enable storage encryption"
  type        = bool
  default     = true
}

variable "KMS_KEY_ID" {
  description = "KMS alias name for storage encryption"
  type        = string
  default     = "alias/aws/rds"
}

variable "DB_TAGS" {
  description = "Tags applied to the RDS instances"
  type        = map(string)
  default = {
    application        = "oncokb"
    "application-id"   = "APM0002310"
    "application-tier" = "tier-2"
    "cost-center"      = "50548"
    env                = "prod"
    "owner-email"      = "gaoj@mskcc.org"
    "service-id"       = "BSN0004304"
  }
}
