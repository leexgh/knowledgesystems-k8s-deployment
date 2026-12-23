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
    cdsi-owner = "luc2@mskcc.org"
    cdsi-app   = "oncokb"
    cdsi-team  = "oncokb"
  }
}

variable "CLUSTER_NAME" {
  description = "Name of the cluster"
  type        = string
  default     = "oncokb-internal"
}

variable "CLUSTER_VER" {
  description = "Kubernetes version of the cluster"
  type        = string
  default     = "1.37"
}

variable "NODEGROUP_VER" {
  description = "Kubernetes version of the cluster"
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
  default     = "vpc-03513b0adc7306bb8"
}

variable "CONTROL_PLANE_SUBNET_IDS" {
  description = "A list of subnet IDs where the EKS cluster control plane (ENIs) will be provisioned"
  type        = list(string)
  default     = ["subnet-0b8e32599dd2a2791", "subnet-04db8bccf989c0bb6", "subnet-0dfcbcefea85008ff", "subnet-0f5e2703f3294e474", "subnet-036108f77d9c1a6e2", "subnet-01969a0bf8ddd3fde", "subnet-069ec4c96a589ca53", "subnet-0cecf4888c3687dc9"]
}

variable "SUBNET_IDS" {
  description = "A list of subnet IDs where the nodes/node groups will be provisioned"
  type        = list(string)
  default     = ["subnet-0b8e32599dd2a2791", "subnet-04db8bccf989c0bb6", "subnet-0dfcbcefea85008ff", "subnet-0f5e2703f3294e474", "subnet-036108f77d9c1a6e2", "subnet-01969a0bf8ddd3fde", "subnet-069ec4c96a589ca53", "subnet-0cecf4888c3687dc9"]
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
