## Lesson 8: Understanding and Using VPCs, Subnets, and Security Groups

### Learning Objectives
- Create a VPC with a public subnet and internet access.
- Understand route tables, IGW, and security groups.
- Launch an EC2 in the VPC.

### Concept Overview 💡
**What is a VPC (Virtual Private Cloud)?**
Think of a VPC like your own private section of the internet. Just like you might have a private network at home or office, a VPC gives you an isolated network environment in AWS where you have complete control.

**Key VPC Components:**
- **VPC**: Your private network space (like your office building)
- **Subnets**: Subdivisions of your VPC (like floors or departments in the building)
- **Internet Gateway (IGW)**: The front door to the internet (like the main entrance)
- **Route Tables**: Traffic directors (like building directory signs)
- **Security Groups**: Instance-level firewalls (like door locks on individual offices)
- **NACLs**: Subnet-level firewalls (like security checkpoints on each floor)

**Public vs Private Subnets:**
- **Public Subnet**: Has a route to the Internet Gateway (can directly access internet)
- **Private Subnet**: No direct internet route (must go through NAT Gateway/Instance for outbound internet)

**CIDR Blocks Explained:**
- CIDR (Classless Inter-Domain Routing) defines IP address ranges
- `10.0.0.0/16` means: network 10.0.0.0 with 65,536 possible IP addresses (10.0.0.1 to 10.0.255.254)
- `10.0.1.0/24` means: subnet with 256 IP addresses (10.0.1.1 to 10.0.1.254)

### Step-by-Step Tutorial

#### UI (Console) - Creating Your Custom VPC

**Method 1: VPC Wizard (Recommended for Beginners)**
1. **Navigate to VPC**: Search "VPC" in AWS Console
2. **Use VPC Wizard**:
   - Click "Create VPC"
   - Select "VPC and more" (this creates VPC + subnets + gateways automatically)
   - **Configuration**:
     - **Name tag**: "MyFirstVPC"
     - **IPv4 CIDR block**: "10.0.0.0/16" 
     - **IPv6 CIDR block**: No IPv6 CIDR block
     - **Tenancy**: Default
     - **Number of AZs**: 1 (for simplicity)
     - **Number of public subnets**: 1
     - **Number of private subnets**: 0 (we'll focus on public first)
     - **NAT gateways**: None (saves money)
     - **VPC endpoints**: None
   - Click "Create VPC"
3. **Review Created Resources**:
   - 1 VPC with your specified CIDR
   - 1 Public subnet 
   - 1 Internet Gateway (attached to VPC)
   - Route tables configured automatically
   - Default Security Group

**Method 2: Manual VPC Creation (For Learning)**
1. **Create VPC**:
   - VPC Dashboard → "Create VPC"
   - Select "VPC only"
   - **Name**: "ManualVPC"
   - **IPv4 CIDR**: "10.0.0.0/16"
   - Click "Create VPC"

2. **Create Internet Gateway**:
   - Left sidebar → "Internet Gateways" → "Create internet gateway"
   - **Name**: "MyFirstIGW"
   - Click "Create internet gateway"
   - **Attach to VPC**: Select your VPC → "Attach internet gateway"

3. **Create Public Subnet**:
   - Left sidebar → "Subnets" → "Create subnet"
   - **VPC**: Select your VPC
   - **Subnet settings**:
     - **Name**: "PublicSubnet"
     - **Availability Zone**: Choose any (e.g., us-east-1a)
     - **IPv4 CIDR block**: "10.0.1.0/24"
   - Click "Create subnet"

4. **Enable Auto-assign Public IP**:
   - Select your subnet → "Actions" → "Modify auto-assign IP settings"
   - Check "Enable auto-assign public IPv4 address"
   - Click "Save"

5. **Create and Configure Route Table**:
   - Left sidebar → "Route Tables" → "Create route table"
   - **Name**: "PublicRouteTable"
   - **VPC**: Select your VPC → "Create route table"
   - **Add Internet Route**:
     - Select your route table → "Routes" tab → "Edit routes"
     - Click "Add route"
     - **Destination**: "0.0.0.0/0" (all internet traffic)
     - **Target**: Internet Gateway → select your IGW
     - Click "Save changes"
   - **Associate with Subnet**:
     - "Subnet associations" tab → "Edit subnet associations"
     - Check your public subnet → "Save associations"

**Step 3: Create Security Group for Your VPC**
1. **Navigate to Security Groups**: Left sidebar → "Security Groups"
2. **Create Security Group**:
   - Click "Create security group"
   - **Name**: "WebServerSG"
   - **Description**: "Allow SSH and HTTP"
   - **VPC**: Select your custom VPC
3. **Add Inbound Rules**:
   - **SSH Rule**:
     - Type: SSH, Port: 22, Source: My IP
   - **HTTP Rule**:
     - Type: HTTP, Port: 80, Source: Anywhere-IPv4
4. **Create security group**

#### CLI (Ubuntu) – public-only VPC
```bash
VPC_ID=$(aws ec2 create-vpc --cidr-block 10.0.0.0/16 --query "Vpc.VpcId" --output text)
aws ec2 modify-vpc-attribute --vpc-id $VPC_ID --enable-dns-hostnames
aws ec2 create-tags --resources $VPC_ID --tags Key=Name,Value=demo-vpc
AZ=$(aws ec2 describe-availability-zones --query "AvailabilityZones[0].ZoneName" --output text)
SUBNET_ID=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block 10.0.1.0/24 --availability-zone $AZ --query "Subnet.SubnetId" --output text)
aws ec2 modify-subnet-attribute --subnet-id $SUBNET_ID --map-public-ip-on-launch
IGW_ID=$(aws ec2 create-internet-gateway --query "InternetGateway.InternetGatewayId" --output text)
aws ec2 attach-internet-gateway --internet-gateway-id $IGW_ID --vpc-id $VPC_ID
RT_ID=$(aws ec2 create-route-table --vpc-id $VPC_ID --query "RouteTable.RouteTableId" --output text)
aws ec2 create-route --route-table-id $RT_ID --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW_ID
aws ec2 associate-route-table --route-table-id $RT_ID --subnet-id $SUBNET_ID
SG_ID=$(aws ec2 create-security-group --group-name demo-sg --description "demo" --vpc-id $VPC_ID --query "GroupId" --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_ID --protocol tcp --port 22 --cidr "$(curl -s https://checkip.amazonaws.com)/32"
```

**Step 4: Test Your VPC**
1. **Launch EC2 Instance in Custom VPC**:
   - Go to EC2 → "Launch instances"
   - Configure as in Lesson 5, but in "Network settings":
     - **VPC**: Select your custom VPC
     - **Subnet**: Select your public subnet
     - **Security group**: Select the "WebServerSG" you created
2. **Verify Internet Connectivity**:
   - SSH into your instance
   - Run: `ping 8.8.8.8` (should work if internet route is correct)
   - Run: `sudo apt update` (should work)

**Understanding What You Built:**
- **Your VPC** (10.0.0.0/16): Your isolated network
- **Public Subnet** (10.0.1.0/24): Where internet-accessible resources go
- **Internet Gateway**: Provides internet access
- **Route Table**: Directs traffic (0.0.0.0/0 → Internet Gateway)
- **Security Group**: Controls what traffic can reach your instances

#### Terraform (Optional)
```hcl
module "vpc" {
  source = "terraform-aws-modules/vpc/aws"
  name   = "demo-vpc"
  cidr   = "10.0.0.0/16"
  azs            = ["us-east-1a"]
  public_subnets = ["10.0.1.0/24"]
  enable_nat_gateway = false
}
```

### Hands-On Exercise 🚀
- Launch an EC2 instance into this subnet and `apt update` to confirm internet access.

### Troubleshooting Tips
- No internet: check 0.0.0.0/0 route to IGW and public IP assignment.
- SSH blocked: verify SG inbound rule and correct IP.

### Cleanup 🧹
```bash
# Terminate any EC2 instances launched in this VPC before proceeding.

# 1) Delete the security group
aws ec2 delete-security-group --group-id $SG_ID

# 2) Disassociate and delete the route table
RTB_ASSOC=$(aws ec2 describe-route-tables --route-table-ids $RT_ID \
  --query 'RouteTables[0].Associations[?SubnetId!=null].RouteTableAssociationId' --output text)
if [ -n "$RTB_ASSOC" ]; then
  aws ec2 disassociate-route-table --association-id $RTB_ASSOC
fi
aws ec2 delete-route-table --route-table-id $RT_ID

# 3) Detach and delete the Internet Gateway
aws ec2 detach-internet-gateway --internet-gateway-id $IGW_ID --vpc-id $VPC_ID
aws ec2 delete-internet-gateway --internet-gateway-id $IGW_ID

# 4) Delete subnet and VPC
aws ec2 delete-subnet --subnet-id $SUBNET_ID
aws ec2 delete-vpc --vpc-id $VPC_ID
```

### Summary / Key Takeaways
- VPC building blocks: subnets, routes, IGW, SGs.

### Next Steps
- Load balancing and auto scaling.

### Mini Quiz ✅
1) What makes a subnet public?  
2) Security Groups are stateful—what does that mean?
