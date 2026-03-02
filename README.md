# Final DevOps Project - Infrastructure as Code

This project deploys a complete DevOps infrastructure on AWS using Terraform and Kubernetes.

## Project Overview

The infrastructure includes:

- **AWS VPC**: Virtual Private Cloud with public and private subnets across 3 Availability Zones
- **EKS**: Kubernetes cluster for container orchestration
- **RDS**: Aurora MySQL database for application persistence
- **ECR**: Elastic Container Registry for Docker images
- **Jenkins**: CI/CD platform for automated builds and deployments
- **Argo CD**: GitOps continuous delivery platform
- **Monitoring**: Prometheus and Grafana for observability

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        AWS Region                           │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              VPC (10.0.0.0/16)                       │  │
│  │  ┌─────────────────────────────────────────────────┐ │  │
│  │  │          Public Subnets (3 AZs)                 │ │  │
│  │  │  - Internet Gateway                              │ │  │
│  │  │  - NAT Gateways                                  │ │  │
│  │  └─────────────────────────────────────────────────┘ │  │
│  │  ┌─────────────────────────────────────────────────┐ │  │
│  │  │         Private Subnets (3 AZs)                 │ │  │
│  │  │  ┌───────────────────────────────────────────┐  │ │  │
│  │  │  │  EKS Cluster                               │  │ │  │
│  │  │  │  - Jenkins Namespace                       │  │ │  │
│  │  │  │  - Argo CD Namespace                       │  │ │  │
│  │  │  │  - Monitoring Namespace                    │  │ │  │
│  │  │  │  - Django App Namespace                    │  │ │  │
│  │  │  └───────────────────────────────────────────┘  │ │  │
│  │  │  ┌───────────────────────────────────────────┐  │ │  │
│  │  │  │  RDS Aurora MySQL Cluster                 │  │ │  │
│  │  │  └───────────────────────────────────────────┘  │ │  │
│  │  └─────────────────────────────────────────────────┘ │  │
│  │                                                       │  │
│  │  ┌─────────────────────────────────────────────────┐ │  │
│  │  │  ECR Repository (Docker Images)                 │ │  │
│  │  └─────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Terraform State Backend                             │  │
│  │  - S3 Bucket (Encrypted)                             │  │
│  │  - DynamoDB State Lock                               │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Prerequisites

- AWS Account with appropriate IAM permissions
- Terraform >= 1.0
- kubectl >= 1.28
- helm >= 3.10
- Docker (for building images)
- Git (for version control)

## Project Structure

```
.
├── main.tf                          # Root module configuration
├── variables.tf                     # Root variables
├── outputs.tf                       # Root outputs
├── backend.tf                       # S3 and DynamoDB backend configuration
│
├── modules/
│   ├── s3-backend/                  # S3 and DynamoDB for Terraform state
│   │   ├── s3.tf
│   │   ├── dynamodb.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── vpc/                         # VPC, Subnets, NAT, IGW
│   │   ├── vpc.tf
│   │   ├── routes.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── ecr/                         # ECR Repository
│   │   ├── ecr.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── eks/                         # EKS Cluster
│   │   ├── eks.tf
│   │   ├── aws_ebs_csi_driver.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── rds/                         # RDS Aurora Database
│   │   ├── aurora.tf
│   │   ├── rds.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── jenkins/                     # Jenkins Helm Release
│   │   ├── jenkins.tf
│   │   ├── providers.tf
│   │   ├── variables.tf
│   │   ├── values.yaml
│   │   └── outputs.tf
│   │
│   └── argo_cd/                     # Argo CD Helm Release
│       ├── argo_cd.tf
│       ├── providers.tf
│       ├── variables.tf
│       ├── values.yaml
│       ├── outputs.tf
│       └── charts/                  # Argo CD application definitions
│           ├── Chart.yaml
│           ├── values.yaml
│           └── templates/
│               ├── application.yaml
│               └── repository.yaml
│
├── charts/
│   └── django-app/                  # Django Helm Chart
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── deployment.yaml
│           ├── service.yaml
│           ├── configmap.yaml
│           ├── hpa.yaml
│           └── _helpers.tpl
│
└── Django/                          # Django Application
    ├── Dockerfile
    ├── Jenkinsfile
    ├── docker-compose.yaml
    ├── requirements.txt
    └── app/
        └── settings.py
```

## Getting Started

### 1. Clone the Repository

```bash
git clone <repository-url>
cd final_project
```

### 2. Configure Terraform Variables

Create a `terraform.tfvars` file:

```hcl
aws_region       = "us-east-1"
environment      = "production"
project_name     = "final-devops-project"

# VPC Configuration
vpc_cidr = "10.0.0.0/16"

# EKS Configuration
eks_cluster_name = "final-project-cluster"
eks_node_groups = {
  desired_size = 3
  min_size     = 2
  max_size     = 6
  instance_type = "t3.medium"
}

# RDS Configuration
rds_instance_class     = "db.t3.micro"
rds_allocated_storage  = 20
rds_db_name            = "appdb"
rds_username           = "admin"
rds_password           = "YourSecurePassword123!"

# ECR Configuration
ecr_repository_name = "django-app"

# S3 and DynamoDB Backend
s3_backend_bucket_name        = "final-project-terraform-state-$(date +%s)"
dynamodb_state_lock_table     = "final-project-terraform-locks"
```

### 3. Initialize Terraform Backend

```bash
# First, create the S3 bucket and DynamoDB table without remote state
terraform init

# Apply the s3-backend module first
terraform apply -target=module.s3_backend

# Then enable remote state in backend.tf and reinitialize
terraform init -migrate-state
```

### 4. Plan Infrastructure Deployment

```bash
terraform plan -out=tfplan
```

Review the plan to ensure all resources will be created as expected.

### 5. Deploy Infrastructure

```bash
terraform apply tfplan
```

This will create:

- VPC with subnets and networking
- EKS cluster with node groups
- RDS Aurora database
- ECR repository
- Jenkins Helm release
- Argo CD Helm release

### 6. Verify Deployment

```bash
# Check EKS cluster
kubectl cluster-info
kubectl get nodes

# Check Jenkins
kubectl get all -n jenkins
kubectl port-forward svc/jenkins 8080:8080 -n jenkins

# Check Argo CD
kubectl get all -n argocd
kubectl port-forward svc/argocd-server 8081:443 -n argocd

# Check application namespace
kubectl get all -n django-app
```

### 7. Access Services

#### Jenkins

1. Port forward: `kubectl port-forward svc/jenkins 8080:8080 -n jenkins`
2. Access: http://localhost:8080
3. Username: `admin`
4. Password: Retrieved from Terraform outputs

#### Argo CD

1. Port forward: `kubectl port-forward svc/argocd-server 8081:443 -n argocd`
2. Access: https://localhost:8081
3. Username: `admin`
4. Password: Retrieved from Terraform outputs

#### Django Application

1. Port forward: `kubectl port-forward svc/django-app 8000:80 -n django-app`
2. Access: http://localhost:8000

## CI/CD Pipeline

The pipeline includes:

1. **SCM (Git)**: Source control for application code
2. **Build**: Docker image build and ECR push via Jenkins
3. **Deploy**: Argo CD detects changes and deploys to EKS
4. **Monitoring**: Prometheus and Grafana monitor the cluster

### Jenkinsfile Stages

- **Checkout**: Clone the repository
- **Build Docker Image**: Create Docker image from Dockerfile
- **Push to ECR**: Push image to Elastic Container Registry
- **Update Helm Chart**: Update image tag in Helm values
- **Deploy with Argo CD**: Trigger Argo CD to deploy
- **Verify Deployment**: Check rollout status

## Monitoring

### Prometheus

- Scrapes metrics from cluster and applications
- Accessible via port-forward or Grafana

### Grafana

- Visualizes metrics from Prometheus
- Pre-configured dashboards for cluster and application monitoring

## Security Considerations

- VPC with public and private subnets
- RDS encryption enabled
- ECR image scanning enabled
- IAM roles with minimum permissions
- Security groups configured for least privilege
- EBS encryption enabled
- Terraform state encrypted in S3

## Database Configuration

The project uses Aurora MySQL for production-ready database:

- Multi-AZ deployment
- Automated backups with 7-day retention
- CloudWatch logs enabled
- Performance insights enabled

## Cleanup

**⚠️ IMPORTANT**: Delete resources to avoid AWS charges.

```bash
# Destroy all infrastructure
terraform destroy

# Confirm that you want to delete all resources
```

**Note**: When using S3 backend, you'll need to:

1. Manually delete the S3 bucket and DynamoDB table after running `terraform destroy`
2. Or use the AWS CLI to clean them up:

```bash
aws s3 rb s3://final-project-terraform-state-bucket --force
aws dynamodb delete-table --table-name final-project-terraform-locks
```

## Troubleshooting

### EKS Cluster Connection Issues

```bash
# Update kubeconfig
aws eks update-kubeconfig --region us-east-1 --name final-project-cluster

# Test connection
kubectl cluster-info
```

### Helm Release Failures

```bash
# Check Helm release status
helm list -A

# Get Helm release details
helm status <release-name> -n <namespace>

# Get logs from Helm hooks
kubectl logs -n <namespace> -l app=<app-name>
```

### RDS Connection Issues

```bash
# Check RDS security groups
aws rds describe-db-clusters

# Verify from EKS node
kubectl run -it --rm debug --image=busybox --restart=Never -- sh
nc -zv <rds-endpoint> 3306
```

## Cost Estimation

Estimated monthly costs:

- EKS Cluster: ~$73
- RDS Aurora (2 instances): ~$200
- NAT Gateway: ~$32
- EC2 (3x t3.medium): ~$100
- Misc (Storage, data transfer): ~$50

**Total: ~$455/month**

## Support

For issues or questions:

1. Check Terraform logs: `TF_LOG=DEBUG terraform apply`
2. Check Kubernetes events: `kubectl describe pod <pod-name> -n <namespace>`
3. Check application logs: `kubectl logs <pod-name> -n <namespace>`

## Contributing

1. Create a new branch for changes
2. Make changes to code
3. Test with `terraform plan`
4. Submit pull request

## License

This project is licensed under the MIT License.

## Author

DevOps Team

---

**Last Updated**: March 2, 2026
**Terraform Version**: >= 1.0
**Kubernetes Version**: >= 1.28
