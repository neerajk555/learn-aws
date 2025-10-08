## Lesson 14: Working with Amazon ECS (Elastic Container Service)

### Learning Objectives
- Understand ECS concepts (Cluster, Task Definition, Service).
- Deploy a containerized nginx on Fargate.
- Optionally front it with an ALB.

### Concept Overview 💡
**What are Containers?**
Think of containers like shipping containers for applications. Just like shipping containers can hold different goods but all use the same transport system, software containers package applications with all their dependencies so they run consistently anywhere.

**Amazon ECS (Elastic Container Service):**
ECS is like a smart container orchestrator - it decides where to run your containers, monitors their health, and replaces them if they fail.

**AWS Fargate vs EC2 Launch Type:**
- **Fargate**: "Serverless containers" - AWS manages the servers, you just specify CPU/memory
- **EC2 Launch Type**: You manage EC2 instances, more control but more work

**Key ECS Concepts:**
- **Cluster**: Group of compute resources (like a server farm)
- **Task Definition**: Blueprint describing your container (like a recipe)
- **Task**: Running instance of a task definition (like a cooked meal from the recipe)
- **Service**: Ensures desired number of tasks are always running (like having multiple chefs)

**Why Use Containers?**
- **Consistency**: Runs the same way on laptop and production
- **Scalability**: Easy to run multiple copies
- **Efficiency**: Lightweight compared to virtual machines
- **Portability**: Move between different environments easily

### Step-by-Step Tutorial

#### UI (Console) - Deploying Your First Container Application

**Step 1: Create ECS Cluster**
1. **Navigate to ECS**: Search "ECS" in AWS Console
2. **Create Cluster**:
   - Click "Create cluster"
   - **Cluster name**: "MyFirstCluster"
   - **Infrastructure**: AWS Fargate (serverless)
   - Keep other defaults
   - Click "Create"

**Step 2: Create Task Definition (Container Blueprint)**
1. **Navigate to Task Definitions**:
   - In ECS left sidebar → "Task definitions"
2. **Create New Task Definition**:
   - Click "Create new task definition"
   - **Task definition family**: "nginx-webapp"
3. **Infrastructure Requirements**:
   - **Launch type**: AWS Fargate
   - **Operating system/Architecture**: Linux/X86_64
   - **Task size**:
     - **CPU**: .25 vCPU (minimum for Fargate)
     - **Memory**: 0.5 GB (512 MB - minimum for Fargate)
   - **Task role**: None (for this simple example)
   - **Task execution role**: Create new role (AWS will auto-create)

4. **Container Definitions**:
   - **Container details**:
     - **Name**: "nginx-container"
     - **Image URI**: "nginx:latest" (pulls from Docker Hub)
     - **Essential**: Yes (checked - if this container stops, the task stops)
   - **Port mappings**:
     - **Container port**: 80
     - **Protocol**: TCP
     - **Port name**: "nginx-80-tcp" (optional)
     - **App protocol**: HTTP
   - **Environment variables**: None needed for nginx
   - **HealthCheck**: Use defaults

5. **Monitoring and Logging** (Optional):
   - Check "Use log collection" to see container logs in CloudWatch
   - **Log group**: "/ecs/nginx-webapp" (auto-created)

6. **Create**: Click "Create"

**Step 3: Create Security Group for Container**
1. **Navigate to EC2 Security Groups**:
   - Go to EC2 → Security Groups → "Create security group"
2. **Security Group Settings**:
   - **Name**: "ECS-Container-SG"
   - **Description**: "Allow HTTP traffic to ECS containers"
   - **VPC**: Select your VPC
   - **Inbound rules**:
     - **Type**: HTTP
     - **Port**: 80
     - **Source**: Anywhere-IPv4 (0.0.0.0/0)
   - Click "Create security group"

**Step 4: Create and Run ECS Service**
1. **Navigate to Your Cluster**:
   - ECS → Clusters → "MyFirstCluster"
2. **Create Service**:
   - In "Services" tab → Click "Create"
3. **Environment**:
   - **Compute options**: Launch type
   - **Launch type**: Fargate
   - **Platform version**: LATEST

4. **Deployment Configuration**:
   - **Application type**: Service (keeps containers running)
   - **Task definition**: 
     - **Family**: nginx-webapp
     - **Revision**: LATEST
   - **Service name**: "nginx-service"
   - **Desired tasks**: 1 (number of containers to run)

5. **Networking**:
   - **VPC**: Select your VPC (default or custom from Lesson 8)
   - **Subnets**: Select public subnets (minimum 1, ideally 2+ for high availability)
   - **Security group**: 
     - Select "Use existing security group"
     - Choose "ECS-Container-SG" you created
   - **Public IP**: ENABLED (so you can access from internet)

6. **Load Balancing** (Optional):
   - For this lesson: None
   - In production: You'd typically use ALB from Lesson 9

7. **Service Auto Scaling** (Optional):
   - For this lesson: None
   - In production: Scale based on CPU/memory usage

8. **Create**: Click "Create"

**Step 5: Access Your Container Application**
1. **Wait for Deployment**:
   - In your service, "Tasks" tab
   - Wait for task status to show "RUNNING" (takes 2-3 minutes)

2. **Get Public IP**:
   - Click on the task ID
   - In "Configuration" section, find "Public IP"
   - Copy the IP address

3. **Test Your Application**:
   - Open browser and go to: `http://<PUBLIC-IP>`
   - You should see the nginx welcome page!

**Step 6: Monitor Your Container**
1. **View Logs**:
   - In your task → "Logs" tab
   - See nginx access logs in real-time
   
2. **Monitor Performance**:
   - "Metrics" tab shows CPU and memory usage
   - CloudWatch has detailed metrics

3. **Task Management**:
   - **Stop Task**: Container stops, service starts new one automatically
   - **Update Service**: Change desired count, task definition, etc.
   - **Scale**: Increase desired tasks for more capacity

**Understanding What Happened:**
- ECS pulled the nginx container image from Docker Hub
- Fargate allocated compute resources (0.25 CPU, 512MB RAM)
- Container started and began serving web pages
- Your security group allowed HTTP traffic from anywhere
- Public IP enabled internet access to your container

#### CLI (Ubuntu)
```bash
aws ecs create-cluster --cluster-name demo-ecs
aws iam create-role --role-name ecsTaskExecutionRole --assume-role-policy-document '{
  "Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"ecs-tasks.amazonaws.com"},"Action":"sts:AssumeRole"}]}'
aws iam attach-role-policy --role-name ecsTaskExecutionRole --policy-arn arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
cat > taskdef.json <<JSON
{
  "family": "nginx-fargate",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "executionRoleArn": "arn:aws:iam::${ACCOUNT_ID}:role/ecsTaskExecutionRole",
  "containerDefinitions": [
    { "name": "nginx", "image": "nginx:latest", "portMappings": [{ "containerPort": 80, "protocol": "tcp" }] }
  ]
}
JSON
aws ecs register-task-definition --cli-input-json file://taskdef.json
VPC_ID=$(aws ec2 describe-vpcs --query "Vpcs[0].VpcId" --output text)
SUB1=$(aws ec2 describe-subnets --filters Name=vpc-id,Values=$VPC_ID --query "Subnets[0].SubnetId" --output text)
SUB2=$(aws ec2 describe-subnets --filters Name=vpc-id,Values=$VPC_ID --query "Subnets[1].SubnetId" --output text)
SG_ID=$(aws ec2 create-security-group --group-name ecs-sg --description "ECS SG" --vpc-id $VPC_ID --query "GroupId" --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 80 --cidr 0.0.0.0/0
aws ecs create-service --cluster demo-ecs --service-name nginx-svc --task-definition nginx-fargate --desired-count 1 --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[$SUB1,$SUB2],securityGroups=[$SG_ID],assignPublicIp=ENABLED}"
```

Get task ENI public IP from the Console or via ENI lookup on the task's attachments.

#### Terraform (Optional)
- Use modules for ECS and ALB for a production-like setup.

### Hands-On Exercise 🚀
- Access the public IP and see the nginx welcome page.

### Troubleshooting Tips
- Unable to reach service: ensure SG allows 80 and tasks have public IPs in public subnets.
- Task stuck PROVISIONING: verify two subnets and proper permissions.

### Cleanup 🧹
```bash
aws ecs update-service --cluster demo-ecs --service nginx-svc --desired-count 0
aws ecs delete-service --cluster demo-ecs --service nginx-svc --force
aws ecs delete-cluster --cluster demo-ecs
aws ec2 delete-security-group --group-id $SG_ID
aws iam detach-role-policy --role-name ecsTaskExecutionRole --policy-arn arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy
aws iam delete-role --role-name ecsTaskExecutionRole
```

### Summary / Key Takeaways
- ECS Fargate runs containers without server management.

### Next Steps
- Run Kubernetes with EKS.

### Mini Quiz ✅
1) What does a Task Definition describe?  
2) Why enable `assignPublicIp` for public access?
