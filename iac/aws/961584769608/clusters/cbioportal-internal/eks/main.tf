locals {
  # Use locals for node groups to enforce required tags
  node_groups = {
    addons = {
      instance_types = ["m5.large"]
      ami_type       = "BOTTLEROCKET_x86_64"
      desired_size   = 2
      max_size       = 3
      min_size       = 2
      labels = {
        (var.LABEL_KEY) = "addons"
      }
    }
  }
}

module "eks_cluster" {
  source       = "app.terraform.io/mskcc/hyc-eks/aws"
  version      = "5.0.1"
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

  # HYC addons
  hyc_addon_configs = {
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

# Ephemeral, so the key is never written to Terraform state.
ephemeral "aws_secretsmanager_secret_version" "argocd_github_app" {
  secret_id = data.terraform_remote_state.secretsmanager.outputs.argocd_github_app_secret_name
}

locals {
  argocd_github_app = jsondecode(ephemeral.aws_secretsmanager_secret_version.argocd_github_app.secret_string)
}

resource "helm_release" "argocd" {
  namespace        = "argocd"
  create_namespace = true
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.14"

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
        # Applies to every repository under this URL that the GitHub App can read.
        credentialTemplates = {
          github-app = {
            type = "git"
            url  = "https://github.com/knowledgesystems"
          }
        }
      }
    })
  ]

  set_wo = [
    for chart_key, secret_key in {
      githubAppID             = "appID"
      githubAppInstallationID = "installationID"
      githubAppPrivateKey     = "privateKey"
      } : {
      name  = "configs.credentialTemplates.github-app.${chart_key}"
      value = local.argocd_github_app[secret_key]
      type  = "string"
    }
  ]
  # Terraform can't detect changes to the secret. Increment this after rotating the key.
  set_wo_revision = 1

  # Provider references only wait for the control plane; pods also need the node groups.
  depends_on = [module.eks_cluster]
}
