output "cluster_id" {
  description = "EKS cluster ID"
  value       = aws_eks_cluster.main.id
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_ca_certificate" {
  description = "EKS cluster CA certificate"
  value       = aws_eks_cluster.main.certificate_authority[0].data
  sensitive   = true
}

output "cluster_token" {
  description = "EKS cluster IAM token"
  value       = data.aws_eks_cluster_auth.cluster.token
  sensitive   = true
}

data "aws_eks_cluster_auth" "cluster" {
  name = aws_eks_cluster.main.name
}
