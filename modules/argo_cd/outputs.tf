output "argocd_server_url" {
  description = "Argo CD server URL"
  value       = var.cluster_endpoint
}

output "argocd_admin_password" {
  description = "Argo CD admin password"
  value       = var.argocd_admin_password
  sensitive   = true
}

output "argocd_namespace" {
  description = "Argo CD namespace"
  value       = kubernetes_namespace.argocd.metadata[0].name
}
