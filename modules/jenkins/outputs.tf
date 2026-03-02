output "jenkins_url" {
  description = "Jenkins URL"
  value       = "http://${kubernetes_service.jenkins.status[0].load_balancer[0].ingress[0].hostname}:8080"
}

output "jenkins_password" {
  description = "Jenkins admin password"
  value       = var.jenkins_admin_password
  sensitive   = true
}

output "jenkins_namespace" {
  description = "Jenkins namespace"
  value       = kubernetes_namespace.jenkins.metadata[0].name
}
