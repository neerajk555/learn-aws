## Lesson 9: Elastic Load Balancing and Auto Scaling Basics

### Learning Objectives
- Create an Application Load Balancer (ALB).
- Build a Launch Template and Auto Scaling Group (ASG).
- Balance traffic and scale instances.

### Concept Overview 💡
**What is Load Balancing?**
Imagine a busy restaurant with multiple servers. Instead of all customers going to one server (who would get overwhelmed), a host distributes customers evenly among all servers. That's exactly what a load balancer does with web traffic!

**Application Load Balancer (ALB):**
- Distributes incoming HTTP/HTTPS traffic across multiple EC2 instances
- Performs health checks - only sends traffic to healthy instances
- Can route traffic based on URL paths, headers, or other rules
- Automatically scales to handle traffic spikes

**Auto Scaling Group (ASG):**
- Automatically launches or terminates EC2 instances based on demand
- Ensures you always have the right number of healthy instances
- Saves money by scaling down during low traffic
- Improves availability by replacing unhealthy instances

**Key Components:**
- **Target Group**: Collection of EC2 instances that receive traffic from the load balancer
- **Launch Template**: Blueprint that defines what type of EC2 instance to create
- **Health Checks**: Regular tests to ensure instances are working properly

### Step-by-Step Tutorial

#### UI (Console) - Building a Scalable Web Application

**Prerequisites**: You need a VPC with at least 2 public subnets in different Availability Zones (use the VPC from Lesson 8, or create one with "VPC and more" option).

**Step 1: Create a Target Group**
1. **Navigate to Target Groups**:
   - Go to EC2 Dashboard → Left sidebar → "Load Balancing" → "Target Groups"
2. **Create Target Group**:
   - Click "Create target group"
   - **Target type**: "Instances" (we're targeting EC2 instances)
   - **Target group name**: "WebServerTargets"
   - **Protocol**: HTTP
   - **Port**: 80
   - **VPC**: Select your custom VPC (from Lesson 8)
3. **Health Check Settings**:
   - **Health check path**: "/" (checks the home page)
   - **Advanced health check settings**:
     - **Healthy threshold**: 2 (number of successful checks needed)
     - **Interval**: 30 seconds (how often to check)
     - **Timeout**: 5 seconds (how long to wait for response)
     - **Unhealthy threshold**: 3 (failed checks before marking unhealthy)
4. **Create**: Click "Next" → "Create target group" (don't register targets yet)

**Step 2: Create Application Load Balancer**
1. **Navigate to Load Balancers**:
   - EC2 Dashboard → "Load Balancing" → "Load Balancers"
2. **Create Load Balancer**:
   - Click "Create load balancer"
   - Select "Application Load Balancer" → "Create"
3. **Basic Configuration**:
   - **Name**: "MyWebALB"
   - **Scheme**: Internet-facing (so it can receive traffic from the internet)
   - **IP address type**: IPv4
4. **Network Mapping**:
   - **VPC**: Select your custom VPC
   - **Mappings**: Select at least 2 Availability Zones
     - For each AZ, select the public subnet
     - You need minimum 2 AZs for high availability
5. **Security Groups**:
   - Click "Create new security group"
   - **Name**: "ALB-SecurityGroup"
   - **Description**: "Allow HTTP traffic to ALB"
   - **Inbound rules**: 
     - Type: HTTP, Port: 80, Source: Anywhere-IPv4 (0.0.0.0/0)
   - Create and select this security group
6. **Listeners and Routing**:
   - **Protocol**: HTTP, **Port**: 80
   - **Default action**: Forward to → Select "WebServerTargets"
7. **Create**: Click "Create load balancer"

**Step 3: Create Launch Template**
1. **Navigate to Launch Templates**:
   - EC2 Dashboard → "Instances" → "Launch Templates"
2. **Create Launch Template**:
   - Click "Create launch template"
   - **Name**: "WebServerTemplate"
   - **Description**: "Template for web servers with nginx"
3. **Application and OS Images**:
   - **AMI**: Ubuntu Server 22.04 LTS (same as Lesson 5)
4. **Instance Type**:
   - **Instance type**: t2.micro (Free Tier eligible)
5. **Key Pair**:
   - Select your existing key pair (from Lesson 5)
6. **Network Settings**:
   - **Subnet**: Don't include in template (ASG will choose)
   - **Security groups**: Create new security group
     - **Name**: "WebServer-SG"
     - **Description**: "Allow HTTP and SSH"
     - **Inbound rules**:
       - SSH (22) from My IP
       - HTTP (80) from ALB Security Group (select the ALB-SecurityGroup)
7. **Advanced Details**:
   - **User data** (paste this script):
```bash
#!/bin/bash
apt update -y
apt install -y nginx
echo "<h1>Hello from $(hostname)</h1>" > /var/www/html/index.html
echo "<p>Instance ID: $(curl -s http://169.254.169.254/latest/meta-data/instance-id)</p>" >> /var/www/html/index.html
systemctl enable nginx --now
```
8. **Create**: Click "Create launch template"

**Step 4: Create Auto Scaling Group**
1. **Navigate to Auto Scaling Groups**:
   - EC2 Dashboard → "Auto Scaling" → "Auto Scaling Groups"
2. **Create Auto Scaling Group**:
   - Click "Create Auto Scaling group"
   - **Name**: "WebServerASG"
   - **Launch template**: Select "WebServerTemplate"
   - Click "Next"
3. **Network**:
   - **VPC**: Select your custom VPC
   - **Subnets**: Select your public subnets (in multiple AZs)
   - Click "Next"
4. **Load Balancing**:
   - Check "Attach to an existing load balancer"
   - **Target groups**: Select "WebServerTargets"
   - **Health checks**: 
     - Check "Turn on Elastic Load Balancing health checks"
     - **Health check grace period**: 300 seconds
   - Click "Next"
5. **Group Size and Scaling**:
   - **Desired capacity**: 2
   - **Minimum capacity**: 1
   - **Maximum capacity**: 4
   - **Scaling policies**: None (we'll keep it simple)
   - Click "Next"
6. **Notifications**: Skip (Next)
7. **Tags**: 
   - Add tag: Key="Name", Value="WebServer-ASG-Instance"
   - Click "Next"
8. **Review and Create**: Click "Create Auto Scaling group"

**Step 5: Test Your Setup**
1. **Wait for Instances**:
   - Go to "Instances" in EC2
   - Wait for 2 instances to launch and pass health checks (5-10 minutes)
2. **Get Load Balancer URL**:
   - Go to "Load Balancers"
   - Select your ALB
   - Copy the "DNS name" (looks like: MyWebALB-123456789.us-east-1.elb.amazonaws.com)
3. **Test Load Balancing**:
   - Open the DNS name in your browser
   - Refresh the page multiple times
   - You should see different instance IDs/hostnames (proving traffic is distributed)
4. **Monitor Health**:
   - Go to "Target Groups" → Select "WebServerTargets" → "Targets" tab
   - All targets should show "healthy" status

#### CLI (Ubuntu) – abbreviated
```bash
# Assumes you have VPC + two public subnets.
TG_ARN=$(aws elbv2 create-target-group --name demo-tg --protocol HTTP --port 80 --vpc-id $VPC_ID --target-type instance --query "TargetGroups[0].TargetGroupArn" --output text)
SG_ALB=$(aws ec2 create-security-group --group-name alb-sg --description "ALB" --vpc-id $VPC_ID --query "GroupId" --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_ALB --protocol tcp --port 80 --cidr 0.0.0.0/0
ALB_ARN=$(aws elbv2 create-load-balancer --name demo-alb --subnets $SUBNET1 $SUBNET2 --security-groups $SG_ALB --scheme internet-facing --type application --query "LoadBalancers[0].LoadBalancerArn" --output text)
aws elbv2 create-listener --load-balancer-arn $ALB_ARN --protocol HTTP --port 80 --default-actions Type=forward,TargetGroupArn=$TG_ARN
```

#### Terraform (Optional)
- Consider `terraform-aws-modules/alb/aws` and `aws_autoscaling_group` resources for concise setup.

### Hands-On Exercise 🚀
- Access the ALB DNS name and refresh to see responses from different instances.

### Troubleshooting Tips
- Unhealthy targets: ensure instance SG allows port 80 from ALB SG.
- No DNS: ALB creation still in progress; wait or check subnets.

### Cleanup 🧹
```bash
# Replace these with your actual names/IDs as needed

# 1) Delete the Auto Scaling Group (force if necessary)
aws autoscaling delete-auto-scaling-group --auto-scaling-group-name $ASG_NAME --force-delete

# 2) Optionally delete Launch Template
aws ec2 delete-launch-template --launch-template-id $LT_ID

# 3) Delete ALB listener(s)
for L in $(aws elbv2 describe-listeners --load-balancer-arn $ALB_ARN --query 'Listeners[].ListenerArn' --output text); do
  aws elbv2 delete-listener --listener-arn $L
done

# 4) Delete ALB
aws elbv2 delete-load-balancer --load-balancer-arn $ALB_ARN

# Wait until deleted before deleting target group
aws elbv2 wait load-balancers-deleted --load-balancer-arns $ALB_ARN || true

# 5) Delete target group
aws elbv2 delete-target-group --target-group-arn $TG_ARN

# 6) Delete ALB security group
aws ec2 delete-security-group --group-id $SG_ALB
```

### Summary / Key Takeaways
- ALB + ASG = scalable, resilient web layer.

### Next Steps
- Monitor with CloudWatch metrics and logs.

### Mini Quiz ✅
1) What determines if a target is healthy?  
2) Why place ALB in at least two AZs?
