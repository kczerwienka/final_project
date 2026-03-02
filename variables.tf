variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "final-devops-project"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "eks_cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "final-project-cluster"
}

variable "eks_node_groups" {
  description = "EKS node group configuration"
  type = object({
    desired_size = number
    min_size     = number
    max_size     = number
    instance_type = string
  })
  default = {
    desired_size = 3
    min_size     = 2
    max_size     = 6
    instance_type = "t3.medium"
  }
}

variable "rds_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "rds_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}

variable "rds_db_name" {
  description = "RDS database name"
  type        = string
  default     = "appdb"
}

variable "rds_username" {
  description = "RDS master username"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "rds_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}

variable "ecr_repository_name" {
  description = "ECR repository name"
  type        = string
  default     = "django-app"
}

variable "s3_backend_bucket_name" {
  description = "S3 bucket name for Terraform backend"
  type        = string
  default     = "final-project-terraform-state"
}

variable "dynamodb_state_lock_table" {
  description = "DynamoDB table name for Terraform state locking"
  type        = string
  default     = "final-project-terraform-locks"
}
