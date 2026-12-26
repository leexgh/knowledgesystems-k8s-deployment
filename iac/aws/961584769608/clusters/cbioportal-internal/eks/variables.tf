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
  description = "Set of default tags that get added to all resources. Avoid changing this as this updates a lot of resources and could lead to disruption. As an alternative, change tags for the individual resources."
  type        = map(string)
  default = {
    cdsi-owner = "nasirz1@mskcc.org"
    cdsi-app   = "cbioportal"
    cdsi-team  = "data-visualization"
  }
}

variable "CLUSTER_NAME" {
  description = "Name of the cluster"
  type        = string
  default     = "cbioportal-internal"
}

variable "CLUSTER_VER" {
  description = "Kubernetes version of the cluster"
  type        = string
  default     = "1.37"
}

variable "NODEGROUP_VER" {
  description = "Kubernetes version of the nodegroups"
  type        = string
  default     = "1.37"
}

variable "CLUSTER_ENV" {
  description = "Environment value for the cluster [prod | dev]"
  type        = string
  default     = "prod"
}

variable "VPC_ID" {
  description = "VPC id for the cluster"
  type        = string
  default     = "vpc-0640de55bef71ba05"
}

variable "CONTROL_PLANE_SUBNET_IDS" {
  description = "A list of subnet IDs where the EKS cluster control plane (ENIs) will be provisioned"
  type        = list(string)
  default     = ["subnet-0d88befce89791374", "subnet-038030318e14c493d", "subnet-0cc165d2506e44830", "subnet-0a843295daad5017e"]
}

variable "SUBNET_IDS" {
  description = "A list of subnet IDs where the nodes/node groups will be provisioned"
  type        = list(string)
  default     = ["subnet-0be2c140b82ed6856", "subnet-038e191c3e2a0047a", "subnet-0c565db337203fdbf", "subnet-0f07bd7df8ea25321"]
}

variable "API_PUBLIC" {
  description = "Enable/Disable public api endpoint for the cluster"
  type        = bool
  default     = true
}

variable "API_PUBLIC_CIDRS" {
  description = "CIDR blocks allowed to reach the public api endpoint"
  type        = list(string)
  default = [
    "140.163.0.0/16",
    "165.1.206.213/32",
    "208.127.183.254/32",
    "3.228.55.42/32",
    "3.95.89.103/32",
  ]
}

variable "API_PRIVATE" {
  description = "Enable/Disable private api endpoint for the cluster"
  type        = bool
  default     = true
}

variable "LABEL_KEY" {
  description = "Default key for node labels"
  type        = string
  default     = "workload"
}

variable "TAINT_KEY" {
  description = "Default key for taints"
  type        = string
  default     = "workload"
}

variable "TAINT_EFFECT" {
  description = "Default effect for taints"
  type        = string
  default     = "NO_SCHEDULE"
}

variable "ROOT_VOL_CONFIG" {
  description = "This is the custom root disk config for nodegroups that need a larger root volume"
  type = object({
    device_name = string
    ebs = object({
      volume_size           = number
      volume_type           = string
      iops                  = number
      throughput            = number
      encrypted             = bool
      delete_on_termination = bool
    })
  })
  default = {
    device_name = "/dev/xvda"
    ebs = {
      volume_size           = 80
      volume_type           = "gp3"
      iops                  = 3000
      throughput            = 125
      encrypted             = true
      delete_on_termination = true
    }
  }
}

variable "DATA_VOL_CONFIG" {
  description = "This is the custom root disk config for nodegroups that need a larger data volume"
  type = object({
    device_name = string
    ebs = object({
      volume_size           = number
      volume_type           = string
      iops                  = number
      throughput            = number
      encrypted             = bool
      delete_on_termination = bool
    })
  })
  default = {
    device_name = "/dev/xvdb"
    ebs = {
      volume_size           = 50
      volume_type           = "gp3"
      iops                  = 3000
      throughput            = 125
      encrypted             = true
      delete_on_termination = true
    }
  }
}

variable "GITHUB_ORG_URL" {
  description = "URL of the GitHub organization whose repositories Argo CD reads using the GitHub App"
  type        = string
  default     = "https://github.com/knowledgesystems"
}

variable "GITHUB_DEPLOYMENT_REPO" {
  description = "Name of the repository in GITHUB_ORG_URL that holds the Argo CD app-of-apps"
  type        = string
  default     = "knowledgesystems-k8s-deployment"
}

variable "ARGOCD_GITHUB_APP_VERSION" {
  description = "Version number to update when github app secrets change."
  type        = number
  default     = 2
}