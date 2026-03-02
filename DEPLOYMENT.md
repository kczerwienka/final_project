# Deployment Steps

## Phase 1: Pre-Deployment Verification

### 1.1 AWS Account Setup

- [ ] Create AWS account with appropriate IAM permissions
- [ ] Configure AWS CLI credentials: `aws configure`
- [ ] Verify AWS CLI access: `aws sts get-caller-identity`

### 1.2 Install Requirements

- [ ] Install Terraform: https://www.terraform.io/downloads.html
- [ ] Install kubectl: https://kubernetes.io/docs/tasks/tools/
- [ ] Install helm: https://helm.sh/docs/intro/install/
- [ ] Install Docker: https://docs.docker.com/get-docker/

### 1.3 Clone Repository

```bash
git clone <repository-url>
cd final_project
```

## Phase 2: Terraform Configuration

### 2.1 Prepare Terraform Variables

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
nano terraform.tfvars
```

### 2.2 Initialize Terraform (without backend)

```bash
terraform init
```

### 2.3 Create S3 Backend Initially

Before enabling S3 backend, you need to create it first:

```bash
# Apply only the s3-backend module
terraform apply -target=module.s3_backend -auto-approve
```

### 2.4 Enable Remote State

Uncomment or ensure S3 backend configuration is active in `backend.tf`

```bash
# Reconfigure Terraform to use S3 backend
terraform init -migrate-state -force-copy
```

## Phase 3: Infrastructure Planning and Review

### 3.1 Plan Infrastructure

```bash
terraform plan -out=tfplan
```

Review the output carefully. Look for:

- All modules being created
- Correct number of resources
- Proper VPC and subnet configuration
- Database nodes in private subnets
- Security groups properly configured

### 3.2 Estimated Costs

Terraform plan should show cost estimates. Verify:

- EKS cluster creation
- RDS Aurora instances
- NAT Gateway costs
- EC2 instances for node groups

## Phase 4: Infrastructure Deployment

### 4.1 Apply Configuration

```bash
terraform apply tfplan
```

This will create:

1. **S3 Backend** - For Terraform state storage
2. **VPC** - Network infrastructure
3. **Security Groups** - Network access control
4. **EKS Cluster** - Kubernetes cluster
5. **RDS Aurora** - Database
6. **ECR** - Container registry
7. **Jenkins** - CI/CD platform
8. **Argo CD** - GitOps deployment

**Duration**: 25-40 minutes

### 4.2 Monitor Deployment

```bash
# Watch EKS cluster creation
watch kubectl get nodes

# Check pod status
watch kubectl get pods -A

# View Jenkins deployment
kubectl get deployment -n jenkins

# View Argo CD deployment
kubectl get deployment -n argocd
```

## Phase 5: Post-Deployment Verification

### 5.1 Get Kubeconfig

```bash
aws eks update-kubeconfig --region us-east-1 --name final-project-cluster
```

### 5.2 Verify Cluster Health

```bash
# Check nodes
kubectl get nodes

# Check all pods
kubectl get pods -A

# Check services
kubectl get svc -A
```

### 5.3 Verify EKS Cluster Status

```bash
kubectl cluster-info
kubectl get componentstatuses
```

### 5.4 Verify Jenkins

```bash
kubectl get all -n jenkins

# Get admin password
kubectl get secret -n jenkins jenkins -o jsonpath='{.data.jenkins-admin-password}' | base64 -d
echo ""
```

### 5.5 Verify Argo CD

```bash
kubectl get all -n argocd

# Get admin password
kubectl get secret -n argocd argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d
echo ""
```

### 5.6 Check Database

```bash
# Get RDS endpoint from Terraform outputs
terraform output rds_endpoint

# Test connection from EKS pod
kubectl run -it --rm debug --image=mysql:8.0 --restart=Never -- \
  mysql -h <rds-endpoint> -u admin -p<password> appdb -e "SELECT version();"
```

## Phase 6: Accessing Services

### 6.1 Jenkins Access

```bash
# Port forward
kubectl port-forward svc/jenkins 8080:8080 -n jenkins

# Access
# http://localhost:8080
# Username: admin
# Password: (from step 5.4)
```

### 6.2 Argo CD Access

```bash
# Port forward
kubectl port-forward svc/argocd-server 8081:443 -n argocd

# Access
# https://localhost:8081
# Username: admin
# Password: (from step 5.5)
```

### 6.3 Django Application

```bash
# Once deployed via Argo CD
kubectl port-forward svc/django-app 8000:80 -n django-app

# Access
# http://localhost:8000
```

## Phase 7: CI/CD Pipeline Setup

### 7.1 Configure Jenkins

1. Access Jenkins at http://localhost:8080
2. Go to Manage Jenkins > Global Tool Configuration
3. Configure Docker and Kubernetes
4. Add credentials for GitHub and AWS

### 7.2 Create Jenkins Pipeline

1. Create new pipeline job
2. Point to Jenkinsfile in repository
3. Configure trigger on SCM push

### 7.3 Configure Argo CD

1. Access Argo CD at https://localhost:8081
2. Add repository: https://github.com/your-repo
3. Create application through UI or apply manifests

## Phase 8: Monitoring Setup

### 8.1 Prometheus

```bash
kubectl get svc -n monitoring | grep prometheus
```

### 8.2 Grafana

```bash
kubectl get svc -n monitoring | grep grafana
kubectl port-forward svc/grafana 3000:80 -n monitoring
```

Access at http://localhost:3000

## Phase 9: Testing

### 9.1 Health Checks

```bash
# EKS health
kubectl get nodes
kubectl get pods -A

# RDS health
terraform output rds_endpoint

# ECR health
aws ecr describe-repositories --repository-names django-app
```

### 9.2 Load Testing

```bash
# Install load testing tool
pip install locust

# Create locustfile.py and test
locust -f locustfile.py
```

## Phase 10: Cleanup (If Needed)

### ⚠️ IMPORTANT: DELETE RESOURCES TO AVOID CHARGES

```bash
# Destroy all Terraform-managed resources
terraform destroy

# Manual cleanup of S3 and DynamoDB (not managed by Terraform if created manually)
aws s3 rb s3://final-project-terraform-state-<timestamp> --force
aws dynamodb delete-table --table-name final-project-terraform-locks

# Delete RDS manual snapshots if any
aws rds describe-db-clusters | grep DBClusterIdentifier
```

## Troubleshooting

### Cannot connect to EKS

```bash
aws eks update-kubeconfig --region us-east-1 --name final-project-cluster
kubectl cluster-info
```

### Jenkins pod not starting

```bash
kubectl describe pod -n jenkins -l app=jenkins
kubectl logs -n jenkins -l app=jenkins
```

### Argo CD sync issues

```bash
kubectl get applications -n argocd
kubectl describe app django-app -n argocd
```

### RDS connection timeout

```bash
# Check security groups
aws rds describe-db-clusters
aws ec2 describe-security-groups | grep rds

# Test from pod
kubectl run -it --rm debug --image=busybox --restart=Never -- sh
nc -zv <rds-endpoint> 3306
```

## Documentation

- [Terraform Documentation](https://www.terraform.io/docs)
- [EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Helm Documentation](https://helm.sh/docs/)
- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Argo CD Documentation](https://argo-cd.readthedocs.io/)

---

**Last Updated**: March 2, 2026
