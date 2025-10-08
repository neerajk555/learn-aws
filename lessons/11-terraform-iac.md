## Lesson 11: Creating Infrastructure as Code with Terraform on AWS

### Learning Objectives
- Install Terraform on Ubuntu.
- Create a simple Terraform project.
- Run init/plan/apply/destroy.

### Concept Overview 💡
Terraform declares desired state for infrastructure and reconciles changes. It uses a state file to track resources.

### Step-by-Step Tutorial
#### CLI (Ubuntu) – Install Terraform
```bash
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common
wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg >/dev/null
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
  sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y terraform
terraform -version
```

Project files:
```hcl
# main.tf
terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}
provider "aws" { region = "us-east-1" }

resource "aws_s3_bucket" "tf_demo" {
  bucket = "your-unique-tf-bucket-name"
}
```

Commands:
```bash
terraform init
terraform plan
terraform apply -auto-approve
terraform state list
terraform destroy -auto-approve
```

#### UI (Console)
- Verify the bucket exists in S3 after apply.

### Hands-On Exercise 🚀
- Create and destroy the S3 bucket using Terraform.

### Troubleshooting Tips
- BucketAlreadyExists: choose a unique name.
- No credentials: set `AWS_PROFILE` or run `aws configure`.

### Cleanup 🧹
```bash
terraform destroy -auto-approve
```

### Summary / Key Takeaways
- IaC brings repeatability and auditability.

### Next Steps
- Deploy relational and NoSQL databases.

### Mini Quiz ✅
1) What does `terraform init` do?  
2) Why is the state file important?
