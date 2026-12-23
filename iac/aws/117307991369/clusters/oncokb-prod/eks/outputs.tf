output "argocd_admin_password_command" {
  description = "Command that prints the initial Argo CD admin password. Kept as a command so the password is not stored in state."
  value       = "aws eks update-kubeconfig --name ${module.eks_cluster.cluster_name} --region ${var.AWS_REGION} && kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
}
