## Lesson 4: Understanding AWS Global Infrastructure (Regions, AZs, Edge Locations)

### Learning Objectives
- Understand Regions, Availability Zones (AZs), and Edge Locations.
- Choose a primary region.
- Query regions and AZs with the CLI.

### Concept Overview 💡
Regions are geographies; AZs are separate data centers within a region; Edge Locations accelerate content via CloudFront and DNS via Route 53.

### Step-by-Step Tutorial
#### UI (Console)
- Use the region selector (top-right) to view/choose a region.
- Check service availability by region.

#### CLI (Ubuntu)
```bash
aws ec2 describe-regions --all-regions --output table
aws ec2 describe-availability-zones --region us-east-1 --output table
aws configure set region us-east-1
```

#### Terraform (Optional)
```hcl
provider "aws" {
  region = var.region
}

variable "region" { default = "us-east-1" }
```

### Hands-On Exercise 🚀
- Pick your primary region and set it with `aws configure set region <region>`.

### Troubleshooting Tips
- Missing service? Switch to a region where it’s available.

### Cleanup 🧹
- None.

### Summary / Key Takeaways
- Regions/AZs underpin resilience and latency.

### Next Steps
- Launch your first EC2 instance.

### Mini Quiz ✅
1) Why use multiple AZs?  
2) Where do you change the region in the Console?
