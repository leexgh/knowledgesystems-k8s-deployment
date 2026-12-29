# Default for PVCs that don't name a class. EKS creates its own gp2 class, which isn't the default.
resource "kubernetes_storage_class_v1" "gp3" {
  metadata {
    name = "gp3"
    annotations = {
      "storageclass.kubernetes.io/is-default-class" = "true"
    }
  }

  storage_provisioner    = "ebs.csi.aws.com"
  reclaim_policy         = "Delete"
  volume_binding_mode    = "WaitForFirstConsumer"
  allow_volume_expansion = true

  parameters = {
    type      = "gp3"
    encrypted = "true"
  }

  # Provider references only wait for the control plane; this also waits for the EBS CSI addon.
  depends_on = [module.eks_cluster]
}
