data "aws_caller_identity" "current" {}

data "terraform_remote_state" "secretsmanager" {
  backend = "s3"
  config = {
    bucket = "k8s-terraform-state-storage-961584769608"
    key    = "terraform/961584769608/secretsmanager.tfstate"
    region = "us-east-1"
  }
}

data "terraform_remote_state" "rds" {
  backend = "s3"
  config = {
    bucket = "k8s-terraform-state-storage-961584769608"
    key    = "terraform/961584769608/rds.tfstate"
    region = "us-east-1"
  }
}
