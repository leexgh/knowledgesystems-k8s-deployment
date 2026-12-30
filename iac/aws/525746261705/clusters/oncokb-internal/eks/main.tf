locals {
  # Use locals for node groups to enforce required tags
  node_groups = {
    lg-general = {
      instance_types = ["t4g.xlarge"]
      ami_type       = "BOTTLEROCKET_ARM_64"
      desired_size   = 3
      max_size       = 3
      min_size       = 3
      labels = {
        (var.LABEL_KEY) = "lg-general"
      }
    }
    traefik = {
      instance_types = ["t4g.small"]
      ami_type       = "BOTTLEROCKET_ARM_64"
      desired_size   = 2
      max_size       = 2
      min_size       = 2
      # subnet_ids     = ["subnet-0b8e32599dd2a2791", "subnet-04db8bccf989c0bb6", "subnet-0dfcbcefea85008ff", "subnet-0f5e2703f3294e474"]
      labels = {
        (var.LABEL_KEY) = "traefik"
      }
    }
    addons = {
      instance_types = ["m7i.large"]
      ami_type       = "BOTTLEROCKET_x86_64"
      desired_size   = 1
      max_size       = 1
      min_size       = 1
      labels = {
        (var.LABEL_KEY) = "addons"
      }
    }
    legacy-apps = {
      instance_types = ["t3.medium"]
      ami_type       = "BOTTLEROCKET_x86_64"
      desired_size   = 1
      max_size       = 2
      min_size       = 1
      taints = {
        dedicated = {
          key    = "workload"
          value  = "legacy-apps"
          effect = "NO_SCHEDULE"
        }
      }
      labels = {
        (var.LABEL_KEY) = "legacy-apps"
      }
    }
  }
}

module "eks_cluster" {
  source       = "app.terraform.io/mskcc/hyc-eks/aws"
  cluster_name = var.CLUSTER_NAME

  # General EKS Config
  cluster_version = var.CLUSTER_VER
  tags = {
    Environment = var.CLUSTER_ENV
  }

  # Network Config
  vpc_id                   = var.VPC_ID
  control_plane_subnet_ids = var.CONTROL_PLANE_SUBNET_IDS
  subnet_ids               = var.SUBNET_IDS

  # Disable logging to avoid Cloudwatch costs
  cluster_enabled_log_types   = []
  create_cloudwatch_log_group = false

  # API Controls
  cluster_endpoint_public_access       = var.API_PUBLIC
  cluster_endpoint_public_access_cidrs = var.API_PUBLIC_CIDRS
  cluster_endpoint_private_access      = var.API_PRIVATE

  hyc_addon_configs = {
    efscsi = {
      create = false
    }
    observability = {
      create = false
    }
  }

  # EKS Managed Node Groups
  eks_managed_node_groups = {
    for name, config in local.node_groups : name => merge(config, {
      cluster_version = try(config.version, var.NODEGROUP_VER)
      tags = merge(
        try(config.tags, var.AWS_DEFAULT_TAGS),
        {
          "nodegroup-name" = name
          "resource-name"  = name
        }
      )
    })
  }
}

module "iam" {
  source       = "../iam"
  CLUSTER_NAME = module.eks_cluster.cluster_name
  AWS_REGION   = var.AWS_REGION
}

resource "helm_release" "argocd" {
  namespace        = "argocd"
  create_namespace = true
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.13"

  values = [
    yamlencode({
      global = {
        nodeSelector = {
          (var.LABEL_KEY) = "addons"
        }
      }
      configs = {
        params = {
          # TLS terminates at the load balancer in front of Traefik.
          "server.insecure" = true
        }
      }
    })
  ]

  # Provider references only wait for the control plane; pods also need the node groups.
  depends_on = [module.eks_cluster]
}
