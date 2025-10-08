## Lesson 7: Managing IAM Roles, Policies, and Permissions

### Learning Objectives
- Distinguish users, roles, and policies.
- Create least-privilege policies.
- Attach an IAM role to EC2 for S3 access.

### Concept Overview 💡
Users are people; roles are assumed by services (like EC2). Policies define allowed actions and resources.

### Step-by-Step Tutorial
#### UI (Console)
1) IAM > Roles > Create role > Trusted entity: EC2.  
2) Attach permissions: Start with S3 read (or custom).  
3) Name it `EC2S3ReadOnlyRole`.  
4) EC2 > Instances > Select instance > Actions > Security > Modify IAM role > Attach the role.

#### CLI (Ubuntu)
Create trust and permission policies:
```bash
cat > trust.json <<'JSON'
{
  "Version":"2012-10-17",
  "Statement":[{"Effect":"Allow","Principal":{"Service":"ec2.amazonaws.com"},"Action":"sts:AssumeRole"}]
}
JSON

cat > permissions.json <<'JSON'
{
  "Version":"2012-10-17",
  "Statement":[{"Effect":"Allow","Action":["s3:GetObject","s3:ListBucket"],"Resource":["arn:aws:s3:::YOUR_BUCKET","arn:aws:s3:::YOUR_BUCKET/*"]}]
}
JSON

aws iam create-role --role-name EC2S3ReadOnlyRole --assume-role-policy-document file://trust.json
aws iam put-role-policy --role-name EC2S3ReadOnlyRole --policy-name S3ReadOnlyInline --policy-document file://permissions.json
aws iam create-instance-profile --instance-profile-name EC2S3ReadOnlyProfile
aws iam add-role-to-instance-profile --instance-profile-name EC2S3ReadOnlyProfile --role-name EC2S3ReadOnlyRole
aws ec2 associate-iam-instance-profile --instance-id $INSTANCE_ID --iam-instance-profile Name=EC2S3ReadOnlyProfile
```

#### Terraform (Optional)
```hcl
resource "aws_iam_role" "ec2_s3" {
  name = "EC2S3ReadOnlyRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}

resource "aws_iam_role_policy" "s3_read" {
  name = "S3ReadOnlyInline"
  role = aws_iam_role.ec2_s3.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{ Effect = "Allow", Action = ["s3:GetObject","s3:ListBucket"], Resource = ["arn:aws:s3:::${var.bucket}","arn:aws:s3:::${var.bucket}/*"] }]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "EC2S3ReadOnlyProfile"
  role = aws_iam_role.ec2_s3.name
}

variable "bucket" {}
```

### Hands-On Exercise 🚀
- From your EC2 instance, run `aws s3 ls s3://<YOUR_BUCKET>` without embedding credentials.

### Troubleshooting Tips
- Wait a minute after creating instance profile—eventual consistency.
- AccessDenied: Check bucket ARN and policy.

### Cleanup 🧹
```bash
aws iam remove-role-from-instance-profile --instance-profile-name EC2S3ReadOnlyProfile --role-name EC2S3ReadOnlyRole
aws iam delete-instance-profile --instance-profile-name EC2S3ReadOnlyProfile
aws iam delete-role-policy --role-name EC2S3ReadOnlyRole --policy-name S3ReadOnlyInline
aws iam delete-role --role-name EC2S3ReadOnlyRole
```

### Summary / Key Takeaways
- Prefer roles for services; avoid storing long-lived keys.

### Next Steps
- Build your own VPC networking.

### Mini Quiz ✅
1) What’s the difference between a user and a role?  
2) Why use an instance profile with EC2?
