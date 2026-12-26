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
          # TLS terminates at Traefik, which forwards plain HTTP to this server.
          "server.insecure" = true
        }
        # Applies to every repository under this URL that the GitHub App can read.
        credentialTemplates = {
          github-app = {
            type = "git"
            url  = var.GITHUB_ORG_URL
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
  set_wo_revision = var.ARGOCD_GITHUB_APP_VERSION

  # Provider references only wait for the control plane; pods also need the node groups.
  depends_on = [module.eks_cluster]
}

# Parent app-of-apps. A separate release because the Application CRD must exist first.
resource "helm_release" "argocd_apps" {
  namespace   = helm_release.argocd.namespace
  name        = "argocd-apps"
  repository  = "https://argoproj.github.io/argo-helm"
  chart       = "argocd-apps"
  version     = "2.0.10"
  max_history = 3

  values = [
    yamlencode({
      applications = {
        # No syncPolicy, so adding or removing apps is a manual sync.
        argocd = {
          namespace = helm_release.argocd.namespace
          project   = "default"
          sources = [
            {
              repoURL        = "${var.GITHUB_ORG_URL}/${var.GITHUB_DEPLOYMENT_REPO}"
              path           = "argocd/aws/${data.aws_caller_identity.current.account_id}/clusters/${var.CLUSTER_NAME}/apps/argocd"
              targetRevision = "HEAD"
              directory = {
                recurse = true
              }
            }
          ]
          destination = {
            namespace = helm_release.argocd.namespace
            server    = "https://kubernetes.default.svc"
          }
        }
      }
    })
  ]
}
