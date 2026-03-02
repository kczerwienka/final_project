module "s3_backend" {
  source = "./modules/s3-backend"

  bucket_name       = var.s3_backend_bucket_name
  dynamodb_table    = var.dynamodb_state_lock_table
  environment       = var.environment
  project_name      = var.project_name
}

module "vpc" {
  source = "./modules/vpc"

  vpc_cidr     = var.vpc_cidr
  vpc_name     = "${var.project_name}-vpc"
  environment  = var.environment
  project_name = var.project_name

  depends_on = [module.s3_backend]
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = var.ecr_repository_name
  environment     = var.environment
  project_name    = var.project_name

  depends_on = [module.vpc]
}

module "eks" {
  source = "./modules/eks"

  cluster_name            = var.eks_cluster_name
  vpc_id                  = module.vpc.vpc_id
  private_subnet_ids      = module.vpc.private_subnet_ids
  public_subnet_ids       = module.vpc.public_subnet_ids
  node_desired_size       = var.eks_node_groups.desired_size
  node_min_size           = var.eks_node_groups.min_size
  node_max_size           = var.eks_node_groups.max_size
  node_instance_type      = var.eks_node_groups.instance_type
  environment             = var.environment
  project_name            = var.project_name

  depends_on = [module.vpc, module.ecr]
}

module "rds" {
  source = "./modules/rds"

  vpc_id                 = module.vpc.vpc_id
  db_subnet_group_name   = "${var.project_name}-db-subnet"
  private_subnet_ids     = module.vpc.private_subnet_ids
  allocated_storage      = var.rds_allocated_storage
  instance_class         = var.rds_instance_class
  db_name                = var.rds_db_name
  master_username        = var.rds_username
  master_userpassword    = var.rds_password
  environment            = var.environment
  project_name           = var.project_name

  depends_on = [module.vpc]
}

module "jenkins" {
  source = "./modules/jenkins"

  cluster_name     = module.eks.cluster_name
  cluster_endpoint = module.eks.cluster_endpoint
  cluster_ca_cert  = module.eks.cluster_ca_certificate
  cluster_token    = module.eks.cluster_token
  environment      = var.environment
  project_name     = var.project_name

  depends_on = [module.eks]
}

module "argo_cd" {
  source = "./modules/argo_cd"

  cluster_name     = module.eks.cluster_name
  cluster_endpoint = module.eks.cluster_endpoint
  cluster_ca_cert  = module.eks.cluster_ca_certificate
  cluster_token    = module.eks.cluster_token
  environment      = var.environment
  project_name     = var.project_name

  depends_on = [module.eks, module.jenkins]
}
