# Learn AWS from Scratch on Ubuntu

Welcome! This beginner-friendly course has 15 hands-on lessons designed for Ubuntu users. Each lesson includes:

- Concept overview in plain language
- AWS Console (UI) steps
- AWS CLI commands (Ubuntu compatible)
- Terraform snippets (optional IaC)
- Cleanup steps to avoid charges
- Troubleshooting tips and a mini quiz

Proceed in order for the best experience. Set your default region first:

```bash
aws configure set region us-east-1
```

## Lessons
1. [Lesson 1: Introduction to AWS and Cloud Computing Concepts](lessons/01-introduction-aws.md)
2. [Lesson 2: Setting Up an AWS Account and IAM User](lessons/02-setup-account-iam.md)
3. [Lesson 3: Installing and Configuring the AWS CLI on Ubuntu](lessons/03-install-configure-aws-cli.md)
4. [Lesson 4: Understanding AWS Global Infrastructure (Regions, AZs, Edge Locations)](lessons/04-global-infrastructure.md)
5. [Lesson 5: Launching and Managing EC2 Instances](lessons/05-ec2.md)
6. [Lesson 6: Working with S3 Buckets and Object Storage](lessons/06-s3.md)
7. [Lesson 7: Managing IAM Roles, Policies, and Permissions](lessons/07-iam-roles-policies.md)
8. [Lesson 8: Understanding and Using VPCs, Subnets, and Security Groups](lessons/08-vpc-subnets-sg.md)
9. [Lesson 9: Elastic Load Balancing and Auto Scaling Basics](lessons/09-elb-asg.md)
10. [Lesson 10: Using CloudWatch for Monitoring and Logs](lessons/10-cloudwatch.md)
11. [Lesson 11: Creating Infrastructure as Code with Terraform on AWS](lessons/11-terraform-iac.md)
12. [Lesson 12: Deploying and Managing Databases (RDS, DynamoDB)](lessons/12-databases.md)
13. [Lesson 13: Automating Deployments with AWS CLI and Shell Scripts](lessons/13-automation-cli.md)
14. [Lesson 14: Working with Amazon ECS (Elastic Container Service)](lessons/14-ecs.md)
15. [Lesson 15: Working with Amazon EKS (Elastic Kubernetes Service)](lessons/15-eks.md)

> 💡 Tip: Export your profile for convenience: `export AWS_PROFILE=default` (add to `~/.bashrc`).
