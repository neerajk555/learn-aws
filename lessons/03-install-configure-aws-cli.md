## Lesson 3: Installing and Configuring the AWS CLI on Ubuntu

### Learning Objectives
- Install AWS CLI v2 on Ubuntu.
- Configure credentials, region, and profiles.
- Verify identity and basic API access.

### Concept Overview 💡
The AWS CLI lets you script and automate AWS. You’ll use Access Keys from your IAM user and set a default region.

### Step-by-Step Tutorial
#### UI (Console)
- Generate Access Keys for your IAM user: IAM > Users > YourUser > Security credentials > Create access key.

#### CLI (Ubuntu)
```bash
sudo apt update
sudo apt install -y curl unzip
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
aws --version

aws configure
# AWS Access Key ID: <YOUR_KEY>
# AWS Secret Access Key: <YOUR_SECRET>
# Default region name: us-east-1
# Default output format: json

aws sts get-caller-identity
aws configure list
```

#### Terraform (Optional)
Terraform uses the same credentials from the CLI/profile; no extra setup is needed.

### Hands-On Exercise 🚀
- List regions:
```bash
aws ec2 describe-regions --output table
```

### Troubleshooting Tips
- Command not found: rerun installer and ensure /usr/local/bin is in PATH.
- SignatureDoesNotMatch: re-enter keys; ensure no trailing spaces.

### Cleanup 🧹
- None.

### Summary / Key Takeaways
- CLI v2 installed and configured with your IAM user.

### Next Steps
- Learn AWS regions, AZs, and edge locations.

### Mini Quiz ✅
1) Where are CLI credentials stored on Linux by default?  
2) How do you set a default region permanently for the CLI?
