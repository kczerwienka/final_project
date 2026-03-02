# QUICK START GUIDE

## ✅ Project Structure Complete!

All Terraform modules and application code have been created. This guide will walk you through deploying everything.

---

## 🚀 Step 1: Pre-Deployment Setup (5-10 minutes)

### 1.1 Verify Prerequisites

You need to have installed:

- ✅ Terraform (^1.0)
- ✅ AWS CLI (configured with your credentials)
- ✅ kubectl
- ✅ helm

Check versions:

```bash
terraform --version
aws --version
kubectl version --client
helm version
```

### 1.2 Configure AWS Credentials

```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Default region: us-east-1
```

### 1.3 Verify AWS Access

```bash
aws sts get-caller-identity
```

---

## 📋 Step 2: Prepare Terraform Variables (5 minutes)

### 2.1 Create terraform.tfvars

```bash
cp terraform.tfvars.example terraform.tfvars
```

### 2.2 Edit the file with your values

```bash
# Edit the file with your preferred editor
nano terraform.tfvars
# or
code terraform.tfvars
```

**Important variables to customize:**

- `rds_password`: Use a strong password!
- `s3_backend_bucket_name`: Change to a unique name (bucket names are globally unique)
- `aws_region`: Change if not using us-east-1

---

## 🔧 Step 3: Initialize Terraform Backend (10-15 minutes)

This is critical! The S3 bucket stores your Terraform state.

### 3.1 First Initialization (local state)

```bash
terraform init
```

### 3.2 Create S3 Backend Resources

```bash
terraform apply -target=module.s3_backend -auto-approve
```

**Output**: S3 bucket and DynamoDB table created ✅

### 3.3 Migrate to Remote State

```bash
terraform init -migrate-state -force-copy
```

Respond `yes` to the migration prompt.

---

## 📊 Step 4: Plan Infrastructure (10 minutes)

### 4.1 Create Execution Plan

```bash
terraform plan -out=tfplan
```

### 4.2 Review the Plan

Look at the output and verify:

- ✅ VPC and subnets being created
- ✅ EKS cluster
- ✅ RDS Aurora database
- ✅ ECR repository
- ✅ Jenkins and Argo CD Helm releases

---

## 🚀 Step 5: Deploy Infrastructure (30-45 minutes)

### 5.1 Apply Configuration

```bash
terraform apply tfplan
```

**This will take 30-45 minutes!** Grab a coffee ☕

**What's being created:**

1. VPC with 6 subnets (3 public, 3 private)
2. Internet Gateway and NAT Gateways
3. Security Groups
4. EKS Cluster with 3 t3.medium nodes
5. RDS Aurora MySQL database
6. ECR repository
7. Jenkins (with Helm)
8. Argo CD (with Helm)

### 5.2 Monitor Progress

In another terminal, watch the deployment:

```bash
# Watch nodes coming online
watch kubectl get nodes

# Or watch pods
watch kubectl get pods -A
```

### 5.3 Wait for Completion

The `terraform apply` command will complete when all resources are ready.

---

## ✅ Step 6: Access Your Services (10 minutes)

### 6.1 Update Kubeconfig

```bash
aws eks update-kubeconfig --region us-east-1 --name final-project-cluster
```

### 6.2 Verify Cluster

```bash
kubectl cluster-info
kubectl get nodes
```

### 6.3 Get Service Information

```bash
# Get all outputs
terraform output

# Get specific passwords (from Terraform)
terraform output jenkins_password
terraform output argocd_admin_password
```

---

## 🎯 Step 7: Access Jenkins (CI/CD Platform)

### 7.1 Port Forward

```bash
kubectl port-forward svc/jenkins 8080:8080 -n jenkins
```

### 7.2 Login

- URL: `http://localhost:8080`
- Username: `admin`
- Password: (from Terraform output above)

### 7.3 Configure Jenkins

1. Go to "Manage Jenkins" > "Global Tool Configuration"
2. Configure Docker
3. Configure Kubernetes
4. Add GitHub credentials

---

## 🔄 Step 8: Access Argo CD (GitOps Platform)

### 8.1 Port Forward

```bash
kubectl port-forward svc/argocd-server 8081:443 -n argocd
```

### 8.2 Login

- URL: `https://localhost:8081`
- Username: `admin`
- Password: (from Terraform output)

### 8.3 Configure Argo CD

1. Click "New App"
2. Set Repository URL to your GitHub repo
3. Set Path to "charts/django-app"
4. Set Destination to your cluster
5. Click "Create"

---

## 📦 Step 9: Verify All Components

### 9.1 Check All Pods

```bash
kubectl get pods -A
```

Expected output:

```
NAMESPACE            STATUS
jenkins              1/1 Running
argocd               1/1 Running (argocd-server, argocd-repo-server, argocd-controller)
django-app           (0/1 - not deployed yet)
monitoring           (if enabled)
```

### 9.2 Check Services

```bash
kubectl get svc -A
```

### 9.3 Check RDS Database

```bash
# Get RDS endpoint
terraform output rds_endpoint

# Test connection (optional)
mysql -h <endpoint> -u admin -p
```

### 9.4 Check ECR Repository

```bash
aws ecr describe-repositories --repository-names django-app
aws ecr describe-images --repository-name django-app
```

---

## 🐳 Step 10: Build and Push Docker Image (Optional)

### 10.1 Get ECR Login

```bash
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <aws-account-id>.dkr.ecr.us-east-1.amazonaws.com
```

### 10.2 Build Image

```bash
cd Django
docker build -t django-app:latest .
```

### 10.3 Tag and Push

```bash
docker tag django-app:latest <aws-account-id>.dkr.ecr.us-east-1.amazonaws.com/django-app:latest
docker push <aws-account-id>.dkr.ecr.us-east-1.amazonaws.com/django-app:latest
```

---

## 📞 Support & Troubleshooting

### EKS Connection Issues

```bash
aws eks update-kubeconfig --region us-east-1 --name final-project-cluster
```

### Jenkins Pod Not Starting

```bash
kubectl describe pod -n jenkins -l app=jenkins
kubectl logs -n jenkins -l app=jenkins -f
```

### Argo CD Issues

```bash
kubectl get applications -n argocd
kubectl describe app <app-name> -n argocd
```

### Check Terraform Logs

```bash
export TF_LOG=DEBUG
terraform apply
```

### View Recent Changes

```bash
git log --oneline -10
```

---

## 💸 Important: Cost Management

This infrastructure costs approximately:

- **EKS**: ~$73/month
- **RDS Aurora**: ~$200/month
- **NAT Gateway**: ~$32/month
- **EC2 Instances**: ~$100/month
- **Other**: ~$50/month
- **Total**: ~$455/month

### ⚠️ DELETE WHEN DONE!

When you're finished testing:

```bash
# Step 1: Destroy all Terraform resources
terraform destroy -auto-approve

# Step 2: Wait for completion
# This takes 5-10 minutes

# Step 3: Verify deletion
aws ec2 describe-vpcs | grep final-project
aws rds describe-db-clusters
```

---

## 📚 Next Steps

1. **Deploy Django App**: Push your Django code to GitHub with Jenkinsfile
2. **Setup CI/CD**: Configure Jenkins pipeline to build and push Docker images
3. **Configure Argo CD**: Set up Argo CD to deploy from your repository
4. **Monitor**: Setup Prometheus and Grafana for monitoring
5. **Test**: Run load tests and verify auto-scaling

---

## 📋 Checklist

- [ ] AWS credentials configured
- [ ] Prerequisites installed
- [ ] terraform.tfvars created with correct values
- [ ] Terraform backend initialized with S3
- [ ] Infrastructure deployed with `terraform apply`
- [ ] Kubeconfig updated
- [ ] Jenkins accessible and configured
- [ ] Argo CD accessible and configured
- [ ] ECR repository verified
- [ ] RDS database verified
- [ ] All services running

---

## 🎉 You're Ready!

Your infrastructure is now running! Next, you'll integrate your Django application and set up the CI/CD pipeline.

For detailed documentation, see:

- [README.md](README.md) - Complete project overview
- [DEPLOYMENT.md](DEPLOYMENT.md) - Detailed deployment guide

---

**Need help?** Check the logs or reach out to your mentor!
