## Lesson 2: Setting Up an AWS Account and IAM User

### Learning Objectives
- Create an AWS account safely.
- Secure the root user with MFA and billing alerts.
- Create an admin IAM user for daily work.

### Concept Overview 💡
Treat the root account like a master key—lock it up with MFA and don’t use it day-to-day. Use IAM users/roles with least privilege for normal tasks.

### Step-by-Step Tutorial

#### UI (Console) - Detailed AWS Account Setup

**Step 1: Create Your AWS Account**
1. Go to https://aws.amazon.com and click "Create an AWS Account"
2. **Enter Account Details**:
   - Email address (use one you have access to - this becomes your root account)
   - Password (make it strong - use uppercase, lowercase, numbers, symbols)
   - AWS account name (can be your name or company name)
3. **Contact Information**:
   - Choose "Personal" for learning purposes
   - Fill in your address details accurately
4. **Payment Information**:
   - Add a valid credit/debit card (required even for Free Tier)
   - AWS charges $1 temporarily to verify the card (refunded)
   - Don't worry - you won't be charged if you stay within Free Tier limits
5. **Phone Verification**:
   - Enter your phone number
   - Choose "Text message (SMS)" or "Voice call"
   - Enter the verification code you receive
6. **Support Plan**:
   - Select "Basic support - Free" (perfect for learning)
7. **Confirmation**: You'll receive a confirmation email

**Step 2: Secure Your Root Account (CRITICAL for Security)**
1. **Sign in to AWS Console**: Use the email and password you just created
2. **Enable MFA (Multi-Factor Authentication)**:
   - Search for "IAM" in the top search bar → Click "IAM"
   - In the IAM dashboard, you'll see a "Security Status" section
   - Click "Add MFA for root user"
   - Choose "Virtual MFA device" 
   - Download Google Authenticator or Authy app on your phone
   - Scan the QR code with your authenticator app
   - Enter two consecutive authentication codes from your app
   - Click "Enable Virtual MFA"

**Step 3: Set Up Billing Alerts**
1. **Access Billing Console**:
   - Click your account name (top-right) → "Billing and Cost Management"
   - Or search for "Billing" in the search bar
2. **Enable Billing Preferences**:
   - In the left menu, click "Billing preferences"
   - Check "Receive Free Tier Usage Alerts" 
   - Check "Receive Billing Alerts"
   - Enter your email address for alerts
   - Click "Save preferences"
3. **Set up CloudWatch Billing Alarm (Optional)**:
   - Go to CloudWatch service (search "CloudWatch")
   - Ensure you're in US East (N. Virginia) region
   - Click "Alarms" → "Create alarm"
   - Choose "Select metric" → "Billing" → "Total Estimated Charge"
   - Select USD → "Select metric"
   - Set threshold (e.g., $10) → Create alarm

**Step 4: Create Admin IAM User (For Daily Use)**
1. **Go to IAM Service**: Search "IAM" and click it
2. **Create User Group First**:
   - Click "User groups" in left menu → "Create group"
   - Group name: "Administrators"
   - In "Attach permissions policies", search and select "AdministratorAccess"
   - Click "Create group"
3. **Create IAM User**:
   - Click "Users" in left menu → "Create user"
   - Username: "admin-user" (or your preferred name)
   - Check "Provide user access to the AWS Management Console"
   - Select "I want to create an IAM user"
   - Console password: Choose "Custom password" and set a strong password
   - Uncheck "Users must create a new password at next sign-in" (for convenience)
   - Click "Next"
4. **Add User to Group**:
   - Select "Add user to group"
   - Check the "Administrators" group you created
   - Click "Next"
5. **Review and Create**:
   - Review the settings
   - Click "Create user"
6. **Save Login Information**:
   - Note down the "Console sign-in URL" (looks like: https://123456789012.signin.aws.amazon.com/console)
   - Save the username and password securely
7. **Create Access Keys for CLI**:
   - Click on the newly created user
   - Go to "Security credentials" tab
   - Click "Create access key"
   - Choose "Command Line Interface (CLI)"
   - Check "I understand the above recommendation"
   - Click "Next" → Add description (optional) → "Create access key"
   - **IMPORTANT**: Download the CSV file or copy the Access Key ID and Secret Access Key
   - You'll need these for CLI setup in Lesson 3

**Step 5: Test Your Setup**
1. **Sign Out**: Click your account name → "Sign Out"
2. **Sign In as IAM User**: Use the console sign-in URL and admin-user credentials
3. **Verify Access**: You should see the AWS Console with full access

#### CLI (after Lesson 3 installed)
```bash
# Example: create a read-only user (optional practice)
aws iam create-user --user-name readonly-user
aws iam attach-user-policy --user-name readonly-user \
  --policy-arn arn:aws:iam::aws:policy/ReadOnlyAccess
```

#### Terraform (Optional)
```hcl
resource "aws_iam_user" "readonly" {
  name = "readonly-user"
}

resource "aws_iam_user_policy_attachment" "ro" {
  user       = aws_iam_user.readonly.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
```

### Hands-On Exercise 🚀
- Create admin IAM user and sign in as that user (not root). Enable MFA on both root and admin.

### Troubleshooting Tips
- Access denied? Ensure you switched from root to IAM user and attached policies.
- Can’t find billing preferences? Use search bar: "Billing preferences".

### Cleanup 🧹
- None required for account setup. Keep admin user and MFA.

### Summary / Key Takeaways
- Use IAM users/roles for daily work, root for emergencies only.
- Turn on billing alerts early.

### Next Steps
- Install and configure the AWS CLI on Ubuntu.

### Mini Quiz ✅
1) Why shouldn’t you use the root account daily?  
2) What managed policy gives broad read-only access?
