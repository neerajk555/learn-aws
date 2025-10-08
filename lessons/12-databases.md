## Lesson 12: Deploying and Managing Databases (RDS, DynamoDB)

### Learning Objectives
- Launch a Free Tier MySQL RDS instance.
- Connect from EC2 using mysql-client.
- Create and use a DynamoDB table with CLI.

### Concept Overview 💡
**Databases in the Cloud - Two Different Approaches:**

**Amazon RDS (Relational Database Service):**
Think of RDS like hiring a database administrator. You get a traditional database (MySQL, PostgreSQL, etc.) but AWS handles all the maintenance, backups, patches, and scaling for you.

- **Managed Service**: AWS handles backups, patches, monitoring
- **Relational**: Uses SQL, tables with rows and columns
- **Use Cases**: Traditional applications, complex queries, transactions
- **Engines**: MySQL, PostgreSQL, MariaDB, Oracle, SQL Server
- **Scaling**: Vertical (bigger instances) or read replicas

**Amazon DynamoDB:**
Think of DynamoDB like a super-fast, flexible filing cabinet that can grow infinitely and you only pay for what you store and access.

- **Serverless**: No servers to manage, automatically scales
- **NoSQL**: Uses key-value pairs, no fixed schema
- **Use Cases**: Web applications, gaming, IoT, mobile apps
- **Performance**: Single-digit millisecond latency
- **Scaling**: Automatic, handles millions of requests per second

**When to Use Which:**
- **RDS**: When you need SQL, complex relationships, or migrating existing databases
- **DynamoDB**: When you need speed, scalability, and simple data patterns

### Step-by-Step Tutorial

#### UI (Console) - Amazon RDS MySQL Database

**Step 1: Create RDS Database**
1. **Navigate to RDS**: Search "RDS" in AWS Console
2. **Create Database**:
   - Click "Create database"
   - **Database creation method**: Standard create (more options than Easy create)
3. **Engine Options**:
   - **Engine type**: MySQL
   - **Edition**: MySQL Community (default)
   - **Version**: Keep default (latest stable version)
4. **Templates**:
   - Select "Free tier" (this limits options to stay within free limits)
5. **Settings**:
   - **DB instance identifier**: "demo-mysql-db" (unique name for your database)
   - **Credentials Settings**:
     - **Master username**: "admin" (or your preferred username)
     - **Password**: Choose "Auto generate a password" OR set a strong password
     - **Confirm password**: (if you chose to set manually)
6. **Instance Configuration**:
   - **DB instance class**: db.t3.micro (Free tier eligible)
   - **Storage type**: General Purpose SSD (gp2)
   - **Allocated storage**: 20 GiB (Free tier includes up to 20 GiB)
7. **Connectivity**:
   - **Compute resource**: Don't connect to an EC2 compute resource (we'll do this manually)
   - **VPC**: Default VPC (or your custom VPC from Lesson 8)
   - **DB subnet group**: Default (or create new if using custom VPC)
   - **Public access**: No (more secure - access via EC2 only)
   - **VPC security group**: Create new
     - **Security group name**: "rds-mysql-sg"
   - **Availability Zone**: No preference
   - **Database port**: 3306 (MySQL default)
8. **Database Authentication**:
   - Keep "Password authentication" selected
9. **Additional Configuration**:
   - **Initial database name**: "demodb" (optional - creates a database inside MySQL)
   - **Backup**: Keep defaults (automated backups enabled)
   - **Monitoring**: Keep defaults
   - **Maintenance**: Keep defaults
10. **Create**: Click "Create database"

**Step 2: Configure Security Group for Database Access**
1. **Wait for Database Creation**: Status should show "Available" (takes 10-15 minutes)
2. **Find Security Group**:
   - Select your RDS instance → "Connectivity & security" tab
   - Note the security group name (e.g., "rds-mysql-sg")
3. **Edit Security Group**:
   - Go to EC2 → Security Groups → Find "rds-mysql-sg"
   - Select it → "Inbound rules" tab → "Edit inbound rules"
   - Click "Add rule":
     - **Type**: MySQL/Aurora (port 3306 auto-fills)
     - **Source**: Custom → Select security group of your EC2 instances (e.g., "WebServer-SG" from Lesson 9)
     - This allows only your EC2 instances to connect to the database
   - Click "Save rules"

**Step 3: Connect to RDS from EC2**
1. **Get RDS Endpoint**:
   - In RDS Console → Select your database
   - "Connectivity & security" tab → Copy the "Endpoint" (e.g., demo-mysql-db.c9akq1xy2j4n.us-east-1.rds.amazonaws.com)
2. **Connect to Your EC2 Instance** (from Lesson 5 or 9):
   ```bash
   ssh -i ~/.ssh/ubuntu-key.pem ubuntu@<EC2-PUBLIC-IP>
   ```
3. **Install MySQL Client**:
   ```bash
   sudo apt update
   sudo apt install -y mysql-client
   ```
4. **Connect to RDS**:
   ```bash
   mysql -h demo-mysql-db.c9akq1xy2j4n.us-east-1.rds.amazonaws.com -u admin -p
   # Enter the password you set (or the auto-generated one)
   ```
5. **Test Database Operations**:
   ```sql
   -- Show existing databases
   SHOW DATABASES;
   
   -- Create a new database
   CREATE DATABASE testapp;
   
   -- Use the database
   USE testapp;
   
   -- Create a table
   CREATE TABLE users (
       id INT AUTO_INCREMENT PRIMARY KEY,
       username VARCHAR(50) NOT NULL,
       email VARCHAR(100),
       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
   );
   
   -- Insert sample data
   INSERT INTO users (username, email) VALUES ('alice', 'alice@example.com');
   INSERT INTO users (username, email) VALUES ('bob', 'bob@example.com');
   
   -- Query data
   SELECT * FROM users;
   
   -- Exit
   EXIT;
   ```

#### UI (Console) - Amazon DynamoDB NoSQL Database

**Step 1: Create DynamoDB Table**
1. **Navigate to DynamoDB**: Search "DynamoDB" in AWS Console
2. **Create Table**:
   - Click "Create table"
3. **Table Details**:
   - **Table name**: "UserProfiles"
   - **Partition key**: "UserID" (String) - this is the primary key
   - **Sort key**: Leave empty for this simple example
4. **Table Settings**:
   - Select "Customize settings"
   - **Table class**: DynamoDB Standard
   - **Capacity mode**: On-demand (pay per request - good for variable workloads)
   - **Secondary indexes**: None (for simplicity)
5. **Encryption**: 
   - Keep "Owned by Amazon DynamoDB" (free)
6. **Create**: Click "Create table"

**Step 2: Add Data Using Console**
1. **Access Table Items**:
   - Select your table → "Items" tab → "Create item"
2. **Add Items**:
   - **Item 1**:
     - UserID (String): "user001"
     - Click "Add new attribute" → String → "Name" → "Alice Johnson"
     - Add another → String → "Email" → "alice@example.com"
     - Add another → Number → "Age" → 28
     - Click "Create item"
   - **Item 2**:
     - UserID (String): "user002"
     - Name (String): "Bob Smith"
     - Email (String): "bob@example.com"
     - Age (Number): 35
     - Click "Create item"

**Step 3: Query Data**
1. **Explore Items**:
   - In "Items" tab, you can see all items
   - Use "Scan" to get all items or "Query" to find specific items
2. **Query by Partition Key**:
   - Click "Query" tab
   - Enter UserID: "user001"
   - Click "Run" to find that specific user

**Step 4: Using DynamoDB with Applications**
DynamoDB is designed for programmatic access. Here's how applications typically interact:
- **API calls**: Applications use AWS SDK to put/get/query items
- **Fast**: Single-digit millisecond response times
- **Scalable**: Automatically handles traffic spikes
- **Cost**: Pay only for what you use (storage + requests)

#### CLI (Ubuntu) – DynamoDB
```bash
aws dynamodb create-table \
  --table-name DemoTable \
  --attribute-definitions AttributeName=UserId,AttributeType=S \
  --key-schema AttributeName=UserId,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST

aws dynamodb put-item \
  --table-name DemoTable \
  --item '{"UserId":{"S":"u123"},"Name":{"S":"Alice"}}'

aws dynamodb get-item \
  --table-name DemoTable \
  --key '{"UserId":{"S":"u123"}}'
```

#### Terraform (Optional)
```hcl
resource "aws_dynamodb_table" "demo" {
  name         = "DemoTable"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "UserId"
  attribute { name = "UserId" type = "S" }
}
```

### Hands-On Exercise 🚀
- Create a DynamoDB table and put/get a test item.
- Optionally, create RDS and connect from EC2.

### Troubleshooting Tips
- RDS connection issues: SG 3306 inbound and correct endpoint.
- DynamoDB AccessDenied: verify IAM permissions.

### Cleanup 🧹
```bash
aws dynamodb delete-table --table-name DemoTable
# For RDS:
# aws rds delete-db-instance --db-instance-identifier demo-mysql --skip-final-snapshot
```

### Summary / Key Takeaways
- Choose RDS for relational needs, DynamoDB for NoSQL/scale.

### Next Steps
- Automate deployments with CLI and shell scripts.

### Mini Quiz ✅
1) Which service is serverless: RDS or DynamoDB?  
2) Which port is MySQL?
