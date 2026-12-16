locals {
  cluster_name = "${var.project_name}-${var.environment}-cluster"
}

module "vpc" {
  source               = "./modules/vpc"
  project_name         = var.project_name
  environment          = var.environment
  cluster_name         = local.cluster_name
  vpc_cidr             = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "ecr" {
  source   = "./modules/ecr"
  ecr_repo = "my-app-repo"
}

module "eks" {
  source              = "./modules/eks"
  gitops_eks          = "gitops_cluster"
  kubernetes_version  = var.kubernetes_version
  private_subnet_ids  = module.vpc.private_subnet_ids
  node_instance_types = var.node_instance_types
}
