# End-to-End CI/CD, GitOps & Observability Platform on Amazon EKS

![AWS EKS](https://img.shields.io/badge/AWS-Amazon%20EKS-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)
![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Jenkins](https://img.shields.io/badge/CI-Jenkins-D24939?style=for-the-badge&logo=jenkins&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)
![SonarQube](https://img.shields.io/badge/SAST-SonarQube-4E9BCD?style=for-the-badge&logo=sonarqube&logoColor=white)
![Trivy](https://img.shields.io/badge/Security-Trivy-1904DA?style=for-the-badge&logo=aquasecurity&logoColor=white)
![Argo CD](https://img.shields.io/badge/GitOps-Argo%20CD-EF7B4D?style=for-the-badge&logo=argo&logoColor=white)
![Prometheus](https://img.shields.io/badge/Monitoring-Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white)
![Grafana](https://img.shields.io/badge/Dashboards-Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)

A production-grade DevSecOps, GitOps, and Full-Stack Observability platform built on **Amazon EKS** (`ap-south-2`). The platform automates infrastructure provisioning with modular **Terraform**, enforces shift-left security gates (**SonarQube SAST** and **Trivy** container vulnerability scanning) in both **Jenkins** and **GitHub Actions**, delivers workloads declaratively via **Helm** and **Argo CD**, scales dynamically with **Horizontal Pod Autoscaler (HPA)**, and monitors cluster and application health using **Prometheus**, **Grafana**, and **AWS CloudWatch Container Insights**.

---

## System Architecture

![End-to-End CI/CD, GitOps & Observability Platform on Amazon EKS](docs/architecture.png)

### End-to-End Workflow

1. **Automated CI & DevSecOps Gates (Jenkins & GitHub Actions):**
   * Code pushes to `main` trigger automated unit tests (`pytest` with XML coverage reports) followed by static code analysis and Quality Gate enforcement via **SonarQube**.
   * Builds a hardened, non-root multi-stage **Docker** image (`python:3.12-slim`) and scans it with **Trivy**, failing the pipeline immediately if `HIGH` or `CRITICAL` vulnerabilities are detected.
   * Pushes verified images to **Amazon ECR** and commits the updated image tag back to `helm/eks-microservice/values.yaml` in Git.
2. **Multi-AZ EKS Infrastructure & GitOps Delivery (Terraform, Helm & Argo CD):**
   * **Terraform** provisions a Multi-AZ VPC (`10.0.0.0/16`) across `ap-south-2a`, `ap-south-2b`, and `ap-south-2c`, Amazon ECR with scan-on-push, and an Amazon EKS cluster with OIDC (IRSA) and managed worker nodes.
   * **Argo CD** continuously monitors the Helm chart in Git, automatically reconciling drift (`selfHeal: true`, `prune: true`) into the `prod` namespace.
   * **Horizontal Pod Autoscaler (HPA)** scales application replicas between `2` and `8` pods based on CPU (`65%`) and memory (`75%`) utilization.
3. **Full-Stack Observability (Prometheus, Grafana & CloudWatch):**
   * FastAPI exposes `/metrics` via `prometheus-client`, scraped automatically by **Prometheus** using Kubernetes pod annotations (`prometheus.io/scrape: "true"`).
   * **Grafana** visualizes cluster health, pod resource usage, and application latency/throughput dashboards, while **Amazon CloudWatch Container Insights** collects control-plane logs, node metrics, and SNS threshold alarms.

---

## Repository Structure

```text
eks-gitops-platform/
├── docs/
│   └── architecture.png                # End-to-end AWS EKS & GitOps architecture diagram
├── app/
│   ├── Dockerfile                      # Hardened multi-stage non-root container build
│   ├── main.py                         # FastAPI service with /health, /metrics & /api/compute
│   ├── requirements.txt                # Python dependencies
│   ├── sonar-project.properties        # SonarQube scanner configuration
│   └── test_main.py                    # Pytest unit test suite
├── ci-cd/
│   ├── Jenkinsfile                     # Declarative Jenkins pipeline with SonarQube, Trivy & ECR
│   └── .github/
│       └── workflows/
│           └── ci-gitops.yml           # GitHub Actions OIDC CI/CD + GitOps commit workflow
├── gitops/
│   └── argocd-application.yaml         # Argo CD Application manifest with automated sync & self-heal
├── helm/
│   └── eks-microservice/
│       ├── Chart.yaml                  # Helm chart metadata
│       ├── values.yaml                 # Default values (image tag, resources, HPA thresholds)
│       └── templates/
│           ├── deployment.yaml         # Pod security context, probes & Prometheus annotations
│           ├── hpa.yaml                # HorizontalPodAutoscaler (CPU & Memory)
│           └── service.yaml            # AWS LoadBalancer Service
├── observability/
│   ├── cloudwatch-alarms.tf            # CloudWatch Container Insights CPU alarm & SNS topic
│   └── kube-prometheus-values.yaml     # Prometheus scrape configs, alert rules & Grafana LB config
└── terraform/
    ├── main.tf                         # Root Terraform module wiring (VPC, ECR, EKS)
    ├── outputs.tf                      # Cluster endpoint, ECR URL & kubeconfig command
    ├── variables.tf                    # Region, CIDR, AZs & Kubernetes version variables
    ├── versions.tf                     # Terraform & AWS provider constraints
    └── modules/
        ├── ecr/                        # Amazon ECR repository, AES-256 encryption & lifecycle policy
        ├── eks/                        # EKS cluster, OIDC provider, IAM roles, node group & add-ons
        └── vpc/                        # Multi-AZ VPC, public/private subnets, IGW, NAT & ELB tags
```

---

## Tech Stack

| Layer | Technologies | Purpose |
| :--- | :--- | :--- |
| **Cloud & Infrastructure** | AWS VPC, EKS, ECR, IAM (OIDC), Route 53, ELB/ALB | Multi-AZ container orchestration, private registry & load balancing |
| **Infrastructure as Code** | Terraform (Modular HCL) | Reproducible provisioning of VPC, ECR, EKS & CloudWatch alarms |
| **CI & DevSecOps** | Jenkins, GitHub Actions, SonarQube, Trivy, Docker | Automated testing, SAST quality gates, multi-stage builds & CVE scanning |
| **GitOps & Packaging** | Helm v3, Argo CD | Declarative chart templating & automated drift reconciliation |
| **Autoscaling** | Kubernetes Metrics Server, HPA (`autoscaling/v2`) | Dynamic horizontal pod scaling (`2` to `8` replicas) under load |
| **Observability** | Prometheus, Grafana, AWS CloudWatch Container Insights, SNS | Metrics scraping, custom dashboards, log aggregation & alerting |

---

## Prerequisites

* **AWS CLI v2** configured with permissions for VPC, EC2, EKS, ECR, IAM, CloudWatch, and SNS (`ap-south-2`)
* **Terraform** `>= 1.6.0`
* **kubectl** `>= 1.30` and **Helm** `>= 3.14`
* **Docker** (for local/initial image build and push)
* **GitHub Repository** (`https://github.com/UmeshChandra2001/eks-gitops-platform.git`)
* **SonarQube Server** (for SAST code analysis in Jenkins/GitHub Actions)

---

## End-to-End Deployment Guide

### Step 1: Clone the Repository & Provision Infrastructure with Terraform

```bash
git clone [https://github.com/UmeshChandra2001/eks-gitops-platform.git](https://github.com/UmeshChandra2001/eks-gitops-platform.git)
cd eks-gitops-platform/terraform

terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Capture the Terraform outputs for subsequent steps:

```bash
ECR_URL=$(terraform output -raw ecr_repository_url)
CLUSTER_NAME=$(terraform output -raw eks_cluster_name)
echo "Cluster: $CLUSTER_NAME \vert{} ECR:$ECR_URL"
```

---

### Step 2: Configure `kubectl` & Verify Public Subnet ELB Tags

Update your local kubeconfig and verify worker nodes are `Ready`:

```bash
aws eks update-kubeconfig --region ap-south-2 --name eks-gitops-prod-cluster
kubectl get nodes
```

Verify that all public subnets in the cluster VPC carry the Kubernetes ELB discovery tags so AWS LoadBalancers provision cleanly:

```bash
VPC_ID=$(aws eks describe-cluster --region ap-south-2 --name eks-gitops-prod-cluster --query "cluster.resourcesVpcConfig.vpcId" --output text)
PUBLIC_SUBNETS=$(aws ec2 describe-subnets --region ap-south-2 --filters "Name=vpc-id,Values=$VPC_ID" "Name=map-public-ip-on-launch,Values=true" --query "Subnets[*].SubnetId" --output text)

for SUBNET in $PUBLIC_SUBNETS; do
  aws ec2 create-tags --region ap-south-2 --resources "$SUBNET" --tags "Key=kubernetes.io/role/elb,Value=1" "Key=kubernetes.io/cluster/eks-gitops-prod-cluster,Value=shared"
done
```

---

### Step 3: Install Metrics Server, Argo CD & Prometheus/Grafana

```bash
# 1. Install Kubernetes Metrics Server (required for HPA)
kubectl apply -f [https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml](https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml)

# 2. Install Argo CD
kubectl create namespace argocd
kubectl apply -n argocd -f [https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml](https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml)
kubectl wait --for=condition=available deployment/argocd-server -n argocd --timeout=300s

# Retrieve the initial Argo CD admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo

# 3. Install kube-prometheus-stack (Prometheus + Grafana)
helm repo add prometheus-community [https://prometheus-community.github.io/helm-charts](https://prometheus-community.github.io/helm-charts)
helm repo update
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace \
  -f ../observability/kube-prometheus-values.yaml
```

---

### Step 4: Build & Push the Initial Container Image to Amazon ECR

```bash
cd ../app
aws ecr get-login-password --region ap-south-2 | docker login --username AWS --password-stdin "${ECR_URL%/*}"

docker build -t "$ECR_URL:latest" .
docker push "$ECR_URL:latest"
```

Update `helm/eks-microservice/values.yaml` with your `ECR_URL` and commit the change to `main`:

```bash
cd ..
sed -i "s|repository:.*|repository: ${ECR_URL}|g" helm/eks-microservice/values.yaml
git add helm/eks-microservice/values.yaml
git commit -m "chore: configure ECR repository URL in Helm values"
git push origin main
```

---

### Step 5: Deploy the Application via Argo CD GitOps

```bash
kubectl apply -f gitops/argocd-application.yaml
kubectl get applications -n argocd
```

---

### Step 6: Configure CI Pipelines (GitHub Actions & Jenkins)

* **GitHub Actions (`ci-cd/.github/workflows/ci-gitops.yml`):**
  1. Copy `ci-cd/.github/workflows/ci-gitops.yml` to `.github/workflows/ci-gitops.yml` in the repository root.
  2. Add the following repository secrets under **Settings > Secrets and variables > Actions**:
     * `AWS_GITHUB_ACTIONS_ROLE_ARN`: IAM Role ARN configured for GitHub OIDC with ECR push permissions.
     * `SONAR_TOKEN`: Authentication token from SonarQube.
     * `SONAR_HOST_URL`: URL of your SonarQube instance.
* **Jenkins (`ci-cd/Jenkinsfile`):**
  1. Configure Jenkins credentials: `aws-account-id` (Secret text), `aws-ecr-creds` (AWS Credentials), and `github-pat` (Username with Personal Access Token).
  2. Configure the `SonarQube-Server` system integration and `SonarScanner` global tool, then create a Multibranch or Pipeline job pointing to `ci-cd/Jenkinsfile`.

---

## Verification, HPA Load Testing & Observability

### 1. Check Pods, Services, HPA & Endpoints

```bash
kubectl get pods,svc,hpa -n prod
APP_URL=$(kubectl get svc eks-microservice -n prod -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
echo "Application URL: http://$APP_URL"

# Test health and Prometheus metrics endpoints
curl -s "http://$APP_URL/health" && echo
curl -s "http://$APP_URL/metrics" | head -n 15
```

### 2. Trigger Horizontal Pod Autoscaler (HPA) Scale-Out

Run a temporary load-generator pod targeting `/api/compute` to drive CPU utilization above the `65%` threshold and observe HPA scaling from `2` up to `8` pods:

```bash
kubectl run load-generator --rm -i --tty --image=busybox:1.36 -- /bin/sh -c \
  "while true; do wget -q -O- http://$APP_URL/api/compute?iterations=500000 > /dev/null; done"
```

In a separate terminal, watch HPA and pods scale in real time:

```bash
kubectl get hpa -n prod -w
```

### 3. Access Grafana & Argo CD Dashboards

```bash
# Grafana LoadBalancer URL (Login: admin / ChangeMeStrongPass123!)
GRAFANA_URL=$(kubectl get svc monitoring-grafana -n monitoring -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
echo "Grafana URL: http://$GRAFANA_URL"

# Port-forward Argo CD UI locally (https://localhost:8080)
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

---

## Clean Teardown

To remove all Kubernetes workloads, AWS LoadBalancers, and Terraform-managed infrastructure without incurring ongoing AWS charges:

```bash
kubectl delete -f gitops/argocd-application.yaml
helm uninstall monitoring -n monitoring
kubectl delete namespace argocd monitoring prod

cd terraform
terraform destroy -auto-approve
```****
