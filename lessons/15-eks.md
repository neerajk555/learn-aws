## Lesson 15: Working with Amazon EKS (Elastic Kubernetes Service)

### Learning Objectives
- Understand what Kubernetes and EKS are and why they're useful
- Install kubectl and eksctl tools on Ubuntu
- Create an EKS cluster using both Console and CLI methods
- Deploy containerized applications to Kubernetes
- Understand Kubernetes concepts: pods, deployments, services
- Scale applications and manage workloads
- Monitor and troubleshoot EKS clusters

### Concept Overview 💡
**What is Kubernetes?**
Imagine you're managing a large restaurant chain. Instead of manually telling each chef what to cook and when, you have a smart management system that:
- Automatically assigns work to available chefs
- Replaces chefs who get sick
- Scales up during busy periods
- Ensures consistent quality across all locations

That's essentially what Kubernetes does for containerized applications!

**Kubernetes Key Concepts:**
- **Cluster**: The entire restaurant chain (your computing environment)
- **Nodes**: Individual restaurants (worker machines that run containers)
- **Pods**: Individual dishes being prepared (smallest deployable units, usually 1 container)
- **Deployments**: Recipes and cooking instructions (define how many pods to run and how to update them)
- **Services**: Delivery system (networking that routes traffic to pods)
- **Load Balancer**: Distribution center (spreads incoming orders across all restaurants)

**What is Amazon EKS?**
EKS (Elastic Kubernetes Service) is AWS's managed Kubernetes offering. Think of it like having AWS be your restaurant chain's management company:
- **AWS manages**: The master chefs (control plane), hiring/firing (node management), health inspections (monitoring)
- **You manage**: What food to serve (your applications), how many locations (scaling), special requirements (configurations)

**EKS vs ECS vs Plain EC2:**
- **Plain EC2**: You manage everything (like owning individual restaurants)
- **ECS**: AWS-specific container orchestration (like a franchise with specific rules)
- **EKS**: Industry-standard Kubernetes on AWS (like joining a recognized restaurant association)

**Why Use EKS/Kubernetes?**
- **Portability**: Kubernetes runs everywhere (on-premises, other clouds)
- **Scalability**: Automatically handle traffic spikes
- **Self-healing**: Replace failed containers automatically
- **Rolling updates**: Update applications without downtime
- **Resource efficiency**: Pack more applications onto fewer servers
- **Industry standard**: Skills transfer between companies/clouds

### Step-by-Step Tutorial

#### Prerequisites
- Completed Lessons 1-8 (VPC, IAM, EC2 knowledge)
- At least 2 public subnets in different AZs (from Lesson 8)
- IAM user with administrative permissions
- **Important**: EKS costs more than previous lessons (~$0.10/hour for control plane + EC2 node costs)

#### Part 1: Install Required Tools

**Step 1: Install kubectl (Kubernetes CLI)**
```bash
# Download the latest kubectl
curl -LO "https://dl.k8s.io/release/$(curl -Ls https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

# Make it executable and move to system path
chmod +x kubectl && sudo mv kubectl /usr/local/bin/

# Verify installation
kubectl version --client
```

**Step 2: Install eksctl (EKS Management Tool)**
```bash
# Download eksctl
curl -sSLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_amd64.tar.gz"

# Extract and install
tar -xzf eksctl_Linux_amd64.tar.gz
sudo mv eksctl /usr/local/bin/

# Verify installation
eksctl version
```

**Step 3: Install AWS Load Balancer Controller Prerequisites**
```bash
# Install Helm (Kubernetes package manager)
curl https://balancer.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Verify Helm installation
helm version
```

#### Part 2: Create EKS Cluster

**Method 1: Using AWS Console (Detailed)**

**Step 1: Create EKS Cluster via Console**
1. **Navigate to EKS**: Search "EKS" in AWS Console
2. **Create Cluster**:
   - Click "Create cluster"
   - **Cluster name**: "my-first-eks-cluster"
   - **Kubernetes version**: Keep default (latest)
   - **Cluster service role**: 
     - If you don't have one, click "Create role"
     - This opens IAM in new tab:
       - **Trusted entity type**: AWS service
       - **Service**: EKS - Cluster
       - **Use case**: EKS - Cluster
       - Click "Next" → "Next" → Role name: "eksClusterRole" → "Create role"
     - Back in EKS, refresh and select "eksClusterRole"

3. **Networking Configuration**:
   - **VPC**: Select your VPC (from Lesson 8 or default)
   - **Subnets**: Select at least 2 subnets in different AZs (must be public for this lesson)
   - **Security groups**: Use default (EKS creates appropriate rules)
   - **Cluster endpoint access**: Public and private (recommended)

4. **Configure Logging** (Optional):
   - Enable "API server", "Audit", "Authenticator" for learning
   - This helps with troubleshooting

5. **Add-ons**: 
   - Keep defaults (CoreDNS, kube-proxy, VPC CNI)
   - Click "Next" → "Next" → "Create"

**Step 2: Wait for Cluster Creation**
- Cluster creation takes 10-15 minutes
- Status will show "Creating" then "Active"

**Step 3: Create Node Group (Worker Nodes)**
1. **In your EKS cluster**:
   - Go to "Compute" tab → "Add node group"
   
2. **Node Group Configuration**:
   - **Name**: "worker-nodes"
   - **Node IAM role**: 
     - If you don't have one, create in IAM:
       - Service: EC2
       - Policies: AmazonEKSWorkerNodePolicy, AmazonEKS_CNI_Policy, AmazonEC2ContainerRegistryReadOnly
       - Role name: "eksNodeRole"
   - **Launch template**: None (use default)

3. **Compute and Scaling Configuration**:
   - **AMI type**: Amazon Linux 2 (AL2_x86_64)
   - **Capacity type**: On-Demand
   - **Instance types**: t3.medium (minimum for stable performance)
   - **Disk size**: 20 GiB
   - **Scaling configuration**:
     - **Desired size**: 2
     - **Minimum size**: 1  
     - **Maximum size**: 4

4. **Node Group Network Configuration**:
   - **Subnets**: Select the same subnets as cluster
   - **SSH access**: 
     - Enable if you want to SSH to nodes
     - Select your EC2 key pair

5. **Create**: Click "Next" → "Next" → "Create"

**Method 2: Using eksctl (Faster for Learning)**

```bash
# Create cluster with eksctl (simpler, faster)
eksctl create cluster \
  --name my-first-eks-cluster \
  --region us-east-1 \
  --nodes 2 \
  --node-type t3.medium \
  --managed \
  --with-oidc \
  --ssh-access \
  --ssh-public-key ubuntu-key

# This command creates:
# - EKS cluster
# - Node group with 2 t3.medium instances  
# - All necessary IAM roles
# - VPC and subnets (if you don't have them)
# - Takes 15-20 minutes
```

#### Part 3: Configure kubectl and Verify Cluster

**Step 1: Configure kubectl to Connect to EKS**
```bash
# Update kubeconfig to connect to your cluster
aws eks update-kubeconfig --name my-first-eks-cluster --region us-east-1

# Verify connection
kubectl get nodes
# You should see 2 nodes in "Ready" status

# Check cluster info
kubectl cluster-info
```

**Step 2: Explore Your Cluster**
```bash
# See all namespaces (isolated environments within cluster)
kubectl get namespaces

# See system pods (Kubernetes infrastructure)
kubectl get pods -n kube-system

# See all services
kubectl get services --all-namespaces
```

#### Part 4: Deploy Your First Application

**Understanding the Application Architecture:**
We'll deploy a simple web application with:
- **Deployment**: Manages multiple copies of our app
- **Service**: Provides stable networking to reach our app
- **LoadBalancer**: Exposes our app to the internet

**Step 1: Create Application Manifest**
```bash
# Create a directory for Kubernetes manifests
mkdir k8s-manifests && cd k8s-manifests

# Create deployment and service definition
cat > nginx-app.yaml <<'YAML'
# Deployment: Manages the application pods
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-deployment
  labels:
    app: nginx
spec:
  replicas: 3  # Run 3 copies of our application
  selector:
    matchLabels:
      app: nginx
  template:
    metadata:
      labels:
        app: nginx
    spec:
      containers:
      - name: nginx
        image: nginx:1.21
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: "64Mi"
            cpu: "50m"
          limits:
            memory: "128Mi" 
            cpu: "100m"
---
# Service: Provides networking to the deployment
apiVersion: v1
kind: Service
metadata:
  name: nginx-service
  labels:
    app: nginx
spec:
  type: LoadBalancer  # Creates AWS Load Balancer
  selector:
    app: nginx
  ports:
  - port: 80
    targetPort: 80
    protocol: TCP
YAML
```

**Step 2: Deploy the Application**
```bash
# Apply the configuration to your cluster
kubectl apply -f nginx-app.yaml

# Check deployment status
kubectl get deployments
kubectl get pods
kubectl get services

# Watch for the LoadBalancer to get an external IP (takes 2-3 minutes)
kubectl get service nginx-service --watch
# Press Ctrl+C when EXTERNAL-IP shows an actual IP (not <pending>)
```

**Step 3: Access Your Application**
```bash
# Get the LoadBalancer URL
EXTERNAL_IP=$(kubectl get service nginx-service -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')
echo "Application URL: http://$EXTERNAL_IP"

# Test with curl
curl http://$EXTERNAL_IP

# Or open in browser - you should see nginx welcome page
```

#### Part 5: Kubernetes Management and Scaling

**Step 1: Scale Your Application**
```bash
# Scale up to 5 replicas
kubectl scale deployment nginx-deployment --replicas=5

# Watch pods being created
kubectl get pods --watch
# Press Ctrl+C after seeing 5 pods running

# Scale down to 2 replicas
kubectl scale deployment nginx-deployment --replicas=2
```

**Step 2: Update Your Application (Rolling Update)**
```bash
# Update to a different nginx version
kubectl set image deployment/nginx-deployment nginx=nginx:1.22

# Watch the rollout
kubectl rollout status deployment/nginx-deployment

# See rollout history
kubectl rollout history deployment/nginx-deployment

# Rollback if needed
# kubectl rollout undo deployment/nginx-deployment
```

**Step 3: Explore Pod Details**
```bash
# Get detailed pod information
kubectl get pods -o wide

# Describe a specific pod (replace <pod-name> with actual name)
kubectl describe pod <pod-name>

# See pod logs
kubectl logs <pod-name>

# Execute commands inside a pod
kubectl exec -it <pod-name> -- /bin/bash
# Type 'exit' to leave the pod shell
```

#### Part 6: Monitor and Manage via AWS Console

**Step 1: EKS Console Overview**
1. **Navigate to EKS**: AWS Console → EKS → Clusters → "my-first-eks-cluster"
2. **Overview Tab**: 
   - Cluster status, version, endpoint
   - API server endpoint, certificate authority
3. **Workloads Tab**:
   - See your nginx-deployment
   - Click on it to see pod details, events, logs
4. **Compute Tab**:
   - Node groups and their health
   - Node capacity and utilization
5. **Networking Tab**:
   - VPC, subnets, security groups used by cluster
6. **Add-ons Tab**:
   - CoreDNS, kube-proxy, VPC CNI status
7. **Logging Tab**:
   - CloudWatch logs integration

**Step 2: Monitor via CloudWatch**
1. **Navigate to CloudWatch**: AWS Console → CloudWatch
2. **Container Insights**:
   - See cluster, node, and pod metrics
   - CPU, memory, network, disk utilization
   - Performance monitoring dashboards

**Step 3: Check Load Balancer**
1. **Navigate to EC2**: AWS Console → EC2 → Load Balancers
2. **Find Your ALB**: Look for load balancer created by Kubernetes service
   - Should show targets (your nginx pods)
   - Health check status
   - DNS name matching what kubectl showed

#### Part 7: Advanced Kubernetes Concepts

**Step 1: Namespaces (Multi-tenancy)**
```bash
# Create a new namespace
kubectl create namespace production

# Deploy to specific namespace
kubectl apply -f nginx-app.yaml -n production

# List resources in namespace
kubectl get all -n production

# Switch default namespace context
kubectl config set-context --current --namespace=production
```

**Step 2: ConfigMaps and Secrets**
```bash
# Create a ConfigMap (configuration data)
kubectl create configmap app-config --from-literal=env=production

# Create a Secret (sensitive data)
kubectl create secret generic app-secret --from-literal=password=supersecret

# Use in deployment (update nginx-app.yaml)
# Add under containers spec:
#   env:
#   - name: ENVIRONMENT
#     valueFrom:
#       configMapKeyRef:
#         name: app-config
#         key: env
```

**Step 3: Persistent Storage**
```bash
# Create storage class and persistent volume claim
cat > storage.yaml <<'YAML'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp2-encrypted
provisioner: ebs.csi.aws.com
parameters:
  type: gp2
  encrypted: "true"
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: nginx-storage
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
  storageClassName: gp2-encrypted
YAML

kubectl apply -f storage.yaml
```

#### Terraform (Optional) - Complete EKS Infrastructure
```hcl
# main.tf
module "eks" {
  source = "terraform-aws-modules/eks/aws"
  version = "~> 19.0"

  cluster_name    = "my-first-eks-cluster"
  cluster_version = "1.27"

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # EKS Managed Node Groups
  eks_managed_node_groups = {
    main = {
      min_size     = 1
      max_size     = 3
      desired_size = 2

      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"
    }
  }

  # Cluster access entry
  enable_cluster_creator_admin_permissions = true

  tags = {
    Environment = "learning"
    Terraform   = "true"
  }
}

# VPC module (if needed)
module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "eks-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["us-east-1a", "us-east-1b", "us-east-1c"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  enable_nat_gateway = true
  enable_vpn_gateway = true

  tags = {
    Terraform = "true"
    Environment = "learning"
  }
}

# Kubernetes resources
resource "kubernetes_deployment" "nginx" {
  depends_on = [module.eks]
  
  metadata {
    name = "nginx-deployment"
  }

  spec {
    replicas = 3
    selector {
      match_labels = {
        app = "nginx"
      }
    }
    template {
      metadata {
        labels = {
          app = "nginx"
        }
      }
      spec {
        container {
          image = "nginx:1.21"
          name  = "nginx"
          port {
            container_port = 80
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "nginx" {
  depends_on = [module.eks]
  
  metadata {
    name = "nginx-service"
  }

  spec {
    selector = {
      app = "nginx"
    }
    port {
      port        = 80
      target_port = 80
    }
    type = "LoadBalancer"
  }
}
```

### Hands-On Exercise 🚀

**Exercise 1: Multi-Environment Deployment**
```bash
# Create staging and production namespaces
kubectl create namespace staging
kubectl create namespace production

# Deploy different versions to each environment
# For staging
kubectl apply -f nginx-app.yaml -n staging
kubectl set image deployment/nginx-deployment nginx=nginx:1.21 -n staging

# For production  
kubectl apply -f nginx-app.yaml -n production
kubectl set image deployment/nginx-deployment nginx=nginx:1.20 -n production

# Compare environments
kubectl get pods -n staging
kubectl get pods -n production
```

**Exercise 2: Auto-scaling Setup**
```bash
# Install metrics server for resource metrics
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# Create horizontal pod autoscaler
kubectl autoscale deployment nginx-deployment --cpu-percent=50 --min=2 --max=10

# Check autoscaler status
kubectl get hpa

# Generate load to test scaling (in another terminal)
kubectl run -i --tty load-generator --rm --image=busybox --restart=Never -- /bin/sh
# Inside the pod, run: while true; do wget -q -O- http://nginx-service; done
```

**Exercise 3: Rolling Updates and Rollbacks**
```bash
# Update deployment with new version
kubectl set image deployment/nginx-deployment nginx=nginx:1.22

# Watch the rolling update
kubectl rollout status deployment/nginx-deployment

# Check rollout history
kubectl rollout history deployment/nginx-deployment

# Rollback to previous version
kubectl rollout undo deployment/nginx-deployment

# Rollback to specific revision
kubectl rollout undo deployment/nginx-deployment --to-revision=1
```

### Troubleshooting Tips

**Common Issues and Solutions:**

1. **`kubectl: command not found`**
   - Solution: Re-install kubectl or check PATH
   ```bash
   echo $PATH | grep /usr/local/bin
   which kubectl
   ```

2. **`Unauthorized` with kubectl**
   - Solution: Update kubeconfig and check IAM permissions
   ```bash
   aws eks update-kubeconfig --name my-first-eks-cluster --region us-east-1
   kubectl auth can-i "*" "*"  # Test permissions
   ```

3. **Service EXTERNAL-IP stuck on `<pending>`**
   - Check if subnets are public and have proper tags
   - Verify AWS Load Balancer Controller is installed
   - Check node group security groups allow traffic

4. **Pods stuck in `Pending` state**
   - Check node capacity: `kubectl describe nodes`
   - Check resource requests vs available resources
   - Verify node group scaling configuration

5. **Can't connect to LoadBalancer URL**
   - Check security groups on worker nodes
   - Verify target group health in EC2 console
   - Ensure pods are running: `kubectl get pods`

6. **High costs unexpectedly**
   - EKS control plane: ~$73/month per cluster
   - Worker node costs: EC2 instance pricing
   - LoadBalancer costs: ~$16/month per ALB
   - Always clean up when done learning!

### Cleanup 🧹

**Step 1: Delete Kubernetes Resources**
```bash
# Delete your applications first
kubectl delete -f nginx-app.yaml

# Delete any additional resources
kubectl delete namespace staging
kubectl delete namespace production

# Check for any remaining LoadBalancers (they cost money!)
kubectl get services --all-namespaces
kubectl delete service <service-name> -n <namespace>  # if any LoadBalancer services remain
```

**Step 2: Delete EKS Cluster**
```bash
# If you used eksctl to create the cluster:
eksctl delete cluster --name my-first-eks-cluster --region us-east-1

# This deletes:
# - All worker nodes
# - Node groups
# - EKS cluster
# - Associated IAM roles (created by eksctl)
# Takes 10-15 minutes
```

**Step 3: Verify Cleanup (Important for Cost Control)**
```bash
# Check EKS console - no clusters should remain
aws eks list-clusters --region us-east-1

# Check EC2 instances - no worker nodes should remain  
aws ec2 describe-instances --query 'Reservations[].Instances[?State.Name==`running`].[InstanceId,Tags[?Key==`Name`].Value|[0]]' --output table

# Check Load Balancers - delete any remaining ALBs
aws elbv2 describe-load-balancers --query 'LoadBalancers[].LoadBalancerName' --output table

# Check CloudWatch Log Groups (optional cleanup)
aws logs describe-log-groups --log-group-name-prefix "/aws/eks"
```

**Manual Console Cleanup (if needed):**
1. **EKS Console**: Delete any remaining clusters
2. **EC2 Console**: Terminate any worker nodes not auto-deleted
3. **EC2 Load Balancers**: Delete any ALBs created by Kubernetes services
4. **IAM Console**: Delete EKS-related roles if created manually
5. **CloudWatch**: Delete log groups to avoid storage costs

### Summary / Key Takeaways

**What You Learned:**
- ✅ **Kubernetes Fundamentals**: Pods, deployments, services, namespaces
- ✅ **EKS Management**: Creating clusters, node groups, networking
- ✅ **Application Deployment**: Container orchestration, scaling, updates
- ✅ **AWS Integration**: Load balancers, storage, IAM, monitoring
- ✅ **Operations**: Scaling, rolling updates, troubleshooting

**Key Kubernetes Concepts:**
- **Declarative Management**: Describe desired state, Kubernetes makes it happen
- **Self-Healing**: Automatically replace failed pods and nodes  
- **Scalability**: Horizontal scaling based on demand
- **Rolling Updates**: Zero-downtime application updates
- **Service Discovery**: Built-in DNS and networking between services

**EKS Benefits:**
- **Managed Control Plane**: AWS handles Kubernetes masters
- **AWS Integration**: Native support for ALB, EBS, IAM, CloudWatch
- **Security**: VPC isolation, IAM integration, encrypted etcd
- **Reliability**: Multi-AZ control plane, automatic backups

**Cost Considerations:**
- EKS control plane: $0.10/hour (~$73/month) per cluster
- Worker nodes: Standard EC2 pricing
- Load Balancers: ~$16-23/month per ALB
- Storage: EBS volumes for persistent data
- **Always clean up learning environments!**

### Next Steps

**Intermediate Kubernetes Topics:**
- **GitOps**: Deploy applications using Git workflows
- **Helm Charts**: Package and template Kubernetes applications
- **Ingress Controllers**: Advanced routing and SSL termination
- **Service Mesh**: Istio/Linkerd for microservices communication
- **Monitoring**: Prometheus, Grafana, Jaeger for observability

**Production Considerations:**
- **Multi-environment**: Dev, staging, production clusters
- **CI/CD Integration**: Jenkins, GitLab, GitHub Actions with EKS
- **Security**: Pod security policies, network policies, secrets management
- **Cost Optimization**: Spot instances, cluster autoscaler, right-sizing

**AWS Container Services Comparison:**
- **ECS**: Simpler, AWS-native, good for straightforward container apps
- **EKS**: Industry-standard, portable, complex applications, microservices
- **Fargate**: Serverless containers, no server management
- **App Runner**: Simplest, source-to-container service

### Mini Quiz ✅

1. **What tool is used to apply Kubernetes manifests to a cluster?**
   - Answer: `kubectl` (the Kubernetes command-line tool)

2. **Where in the AWS Console do you find the load balancer created by a Kubernetes Service of type LoadBalancer?**
   - Answer: EC2 → Load Balancers section (it creates an Application Load Balancer)

3. **What's the difference between a Pod and a Deployment in Kubernetes?**
   - Answer: A Pod is a single instance of containers, while a Deployment manages multiple Pods with scaling, updates, and self-healing capabilities

4. **Why might you choose EKS over ECS?**
   - Answer: Portability (Kubernetes runs anywhere), industry standards, advanced orchestration features, and better support for complex microservices architectures

5. **What are the main cost components of running EKS?**
   - Answer: EKS control plane ($0.10/hour), EC2 worker nodes, Load Balancers, and EBS storage for persistent volumes

**Congratulations!** 🎉 You've completed the AWS fundamentals course and deployed a production-ready containerized application on Kubernetes. You now have hands-on experience with the core AWS services used in modern cloud applications!
