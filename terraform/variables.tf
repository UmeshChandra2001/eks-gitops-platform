variable "aws_region" {
  description = "AWS region for EKS and ECR deployment"
  type        = string
  default     = "ap-south-2"
}

variable "project_name" {
  description = "Project prefix for all AWS resources"
  type        = string
  default     = "eks-gitops"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability zones in ap-south-2"
  type        = list(string)
  default     = ["ap-south-2a", "ap-south-2b", "ap-south-2c"]
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]
}

variable "kubernetes_version" {
  type    = string
  default = "1.31"
}

variable "node_instance_types" {
  type    = list(string)
  default = ["m7i-flex.large"]
}
