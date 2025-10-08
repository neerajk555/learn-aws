## Less### Concept Overview 💡
**What is Cloud Computing?**
Imagine instead of buying a car, you could rent one whenever you need it. Cloud computing works the same way with computers! Instead of buying expensive servers and maintaining them, you rent computing power from AWS only when you need it.

**Key Cloud Service Models:**
- **IaaS (Infrastructure as a Service)**: Like renting a bare apartment - you get the basic infrastructure (virtual machines, networks) and set up everything else. Examples: EC2 (virtual servers), VPC (private networks)
- **PaaS (Platform as a Service)**: Like renting a furnished apartment - the platform is ready, just bring your application code. Example: Elastic Beanstalk
- **SaaS (Software as a Service)**: Like staying in a hotel - everything is ready to use. Example: Amazon WorkSpaces (virtual desktops)

**AWS Free Tier Benefits:**
- 750 hours/month of t2.micro EC2 instances for 12 months
- 5GB of S3 storage
- 25GB of DynamoDB storage
- Many other services with generous free limits

**Shared Responsibility Model:**
Think of it like living in an apartment building:
- **AWS secures**: The building structure, elevators, fire systems (physical infrastructure, hypervisor, network)
- **You secure**: Your apartment contents, who gets your keys (your data, applications, operating system, access management)

### Step-by-Step Tutorial (UI, CLI, Terraform)
This is an orientation lesson to familiarize you with AWS concepts and terminology. No resources will be created yet.

#### UI (Console) - Exploring AWS
1. **Visit AWS Homepage**: Go to https://aws.amazon.com
   - Notice the main service categories: Compute, Storage, Database, Machine Learning, etc.
   - Click "Products" in the top menu to see all AWS services

2. **Explore the AWS Console** (you'll create an account in Lesson 2):
   - The AWS Management Console is your web-based dashboard
   - Services are organized by category (Compute, Storage, Database, etc.)
   - The search bar at the top helps you find services quickly
   - The region selector (top-right) shows which geographic region you're working in

3. **Key Services You'll Learn**:
   - **EC2**: Virtual computers in the cloud
   - **S3**: File storage (like Dropbox but for applications)
   - **RDS**: Managed databases (MySQL, PostgreSQL, etc.)
   - **VPC**: Your private network in AWS
   - **IAM**: User and permission management
   - **CloudWatch**: Monitoring and logging

#### CLI & Terraform
- **CLI**: You'll install the AWS Command Line Interface in Lesson 3
- **Terraform**: You'll learn Infrastructure as Code starting in Lesson 11tion to AWS and Cloud Computing Concepts

### Learning Objectives
- Understand cloud computing models and AWS basics.
- Recognize key AWS services you will use in this course.
- Know the Free Tier and shared responsibility model at a high level.

### Concept Overview 💡
Cloud computing lets you rent computing power and services over the internet instead of buying and maintaining hardware. AWS provides compute (EC2), storage (S3), databases (RDS, DynamoDB), networking (VPC), identity (IAM), and more.

- IaaS: Virtual machines and networks (EC2, VPC).
- PaaS: Managed platforms (Elastic Beanstalk).
- SaaS: Fully managed applications (QuickSight).
- Shared Responsibility: AWS secures the cloud; you secure what you put in it.

### Step-by-Step Tutorial (UI, CLI, Terraform)
This is an orientation lesson. No resources will be created.

- UI (Console): Explore https://aws.amazon.com and the AWS Console service list.
- CLI: You’ll set up in Lesson 3.
- Terraform: You’ll use it starting Lesson 11.

### Code / Command Examples
N/A for this lesson.

### Hands-On Exercise 🚀
- Read AWS Shared Responsibility Model (search on AWS docs).
- List 5 AWS services you think you’ll need and why.

### Troubleshooting Tips
- N/A

### Cleanup 🧹
- Nothing to clean up for this lesson.

### Summary / Key Takeaways
- AWS = on-demand services. Start small and build gradually.
- Costs are usage-based; clean up after labs.

### Next Steps
- Set up your AWS account and secure IAM access.

### Mini Quiz ✅
1) Who secures the guest OS on EC2: you or AWS?  
2) Name one IaaS and one PaaS service on AWS.
