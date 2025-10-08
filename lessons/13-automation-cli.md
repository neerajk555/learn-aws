## Lesson 13: Automating Deployments with AWS CLI and Shell Scripts

### Learning Objectives
- Automate resource creation with Bash + AWS CLI.
- Use waiters and idempotent patterns.
- Parameterize scripts.

### Concept Overview 💡
Automation reduces manual errors. Waiters ensure resources are ready before the next step. Parameterization enables reuse across regions.

### Step-by-Step Tutorial
#### CLI (Ubuntu)
Create a simple deployment script that spins up EC2 + S3:
```bash
cat > deploy.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
REGION="${AWS_REGION:-us-east-1}"
BUCKET="auto-deploy-$(date +%s)"
KEY_NAME="auto-key"
SG_NAME="auto-sg"

echo "Region: $REGION"
aws s3api create-bucket --bucket "$BUCKET" --create-bucket-configuration LocationConstraint=$REGION
if ! aws ec2 describe-key-pairs --key-names "$KEY_NAME" >/dev/null 2>&1; then
  aws ec2 create-key-pair --key-name "$KEY_NAME" --query "KeyMaterial" --output text > "$KEY_NAME.pem"
  chmod 400 "$KEY_NAME.pem"
fi
VPC_ID=$(aws ec2 describe-vpcs --query "Vpcs[0].VpcId" --output text)
SG_ID=$(aws ec2 create-security-group --group-name "$SG_NAME" --description "Auto deploy SG" --vpc-id "$VPC_ID" --query "GroupId" --output text)
MYIP=$(curl -s https://checkip.amazonaws.com)
aws ec2 authorize-security-group-ingress --group-id "$SG_ID" --protocol tcp --port 22 --cidr "$MYIP/32"
aws ec2 authorize-security-group-ingress --group-id "$SG_ID" --protocol tcp --port 80 --cidr "0.0.0.0/0"
AMI_ID=$(aws ec2 describe-images --owners 099720109477 --filters "Name=name,Values=ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*" "Name=state,Values=available" --query "sort_by(Images, &CreationDate)[-1].ImageId" --output text)
cat > user-data.txt <<'UD'
#!/bin/bash
apt update -y
apt install -y nginx awscli
echo "Automated $(hostname)" > /var/www/html/index.html
UD
INSTANCE_ID=$(aws ec2 run-instances --image-id "$AMI_ID" --count 1 --instance-type t2.micro --key-name "$KEY_NAME" --security-group-ids "$SG_ID" --user-data file://user-data.txt --query "Instances[0].InstanceId" --output text)
aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"
IP=$(aws ec2 describe-instances --instance-ids "$INSTANCE_ID" --query "Reservations[0].Instances[0].PublicIpAddress" --output text)
echo "Instance running at http://$IP"
EOF
chmod +x deploy.sh
```

Run it with:
```bash
./deploy.sh
```

Create a cleanup script:
```bash
cat > cleanup.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
# Fill in your IDs/names
# aws ec2 terminate-instances --instance-ids <INSTANCE_ID>
# aws ec2 delete-security-group --group-id <SG_ID>
# aws ec2 delete-key-pair --key-name auto-key
# rm -f auto-key.pem
# aws s3 rb s3://<BUCKET> --force
EOF
chmod +x cleanup.sh
```

#### UI (Console)
- Verify resources appear as expected.

#### Terraform (Optional)
- Convert the script behavior into Terraform resources when ready.

### Hands-On Exercise 🚀
- Parameterize REGION via `AWS_REGION` and test in a second region.

### Troubleshooting Tips
- Missing permissions: verify IAM policy includes EC2 and S3.
- Script fails mid-run: re-run after fixing; consider checks for existing resources.

### Cleanup 🧹
- Use the cleanup script to avoid charges.

### Summary / Key Takeaways
- Automation improves speed and consistency.

### Next Steps
- Deploy containers with ECS Fargate.

### Mini Quiz ✅
1) What’s a waiter and why use it?  
2) Name one idempotency practice used above.
