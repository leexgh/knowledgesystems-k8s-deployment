locals {
  account_id                       = data.aws_caller_identity.current.account_id
  permissions_boundary_policy      = "AutomationOrUserServiceRolePermissions"
  external_secrets_namespace       = "external-secrets"
  external_secrets_service_account = "external-secrets"
}

data "aws_caller_identity" "current" {}

# External Secrets Operator policy
resource "aws_iam_policy" "external_secrets" {
  name        = "userServicePolicy-${var.CLUSTER_NAME}-external-secrets"
  description = "Lets External Secrets Operator read secrets tagged cluster-name = ${var.CLUSTER_NAME}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:DescribeSecret",
          "secretsmanager:GetSecretValue",
        ]
        # The permissions boundary only allows secrets named user*.
        Resource = "arn:aws:secretsmanager:${var.AWS_REGION}:${local.account_id}:secret:${var.EXTERNAL_SECRETS_PREFIX}*"
        # Secrets opt in with this tag. Untagged ones, such as the Argo CD GitHub App key, stay out of reach.
        Condition = {
          StringEquals = {
            "aws:ResourceTag/cluster-name" = var.CLUSTER_NAME
          }
        }
      }
    ]
  })
}

# External Secrets Operator role
resource "aws_iam_role" "external_secrets" {
  name        = "userServiceRole-${var.CLUSTER_NAME}-external-secrets"
  description = "Assumed by External Secrets Operator through EKS Pod Identity"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["sts:AssumeRole", "sts:TagSession"]
        Principal = {
          Service = "pods.eks.amazonaws.com"
        }
        Condition = {
          StringEquals = {
            "aws:RequestTag/kubernetes-namespace"       = local.external_secrets_namespace
            "aws:RequestTag/kubernetes-service-account" = local.external_secrets_service_account
          }
        }
      }
    ]
  })

  permissions_boundary = "arn:aws:iam::${local.account_id}:policy/${local.permissions_boundary_policy}"
}

# External Secrets Operator policy attachment
resource "aws_iam_role_policy_attachment" "external_secrets" {
  policy_arn = aws_iam_policy.external_secrets.arn
  role       = aws_iam_role.external_secrets.name
}

# Gives the External Secrets Operator pods the role above
resource "aws_eks_pod_identity_association" "external_secrets" {
  cluster_name    = var.CLUSTER_NAME
  namespace       = local.external_secrets_namespace
  service_account = local.external_secrets_service_account
  role_arn        = aws_iam_role.external_secrets.arn
}
