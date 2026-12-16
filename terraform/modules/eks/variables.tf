variable "gitops_eks" {
  description = "Name of the EKS cluster"
  type        = string
}
variable "kubernetes_version" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "node_instance_types" { type = list(string) }
