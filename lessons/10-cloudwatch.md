## Lesson 10: Using CloudWatch for Monitoring and Logs

### Learning Objectives
- Create CloudWatch alarms.
- Install CloudWatch Agent to send OS metrics and logs.
- Build a simple dashboard.

### Concept Overview 💡
CloudWatch collects metrics and logs. Alarms notify you when thresholds are crossed. The agent pushes system metrics and files like /var/log/syslog.

### Step-by-Step Tutorial
#### UI (Console)
- CloudWatch > Alarms > Create alarm on EC2 CPUUtilization > set threshold and actions.
- CloudWatch > Logs > Explore log groups.

#### CLI (Ubuntu)
```bash
INSTANCE_ID=<your-instance-id>
aws cloudwatch put-metric-alarm \
  --alarm-name "HighCPU-$INSTANCE_ID" \
  --metric-name CPUUtilization \
  --namespace AWS/EC2 \
  --statistic Average \
  --period 300 \
  --threshold 70 \
  --comparison-operator GreaterThanThreshold \
  --dimensions Name=InstanceId,Value=$INSTANCE_ID \
  --evaluation-periods 2
```

CloudWatch Agent on Ubuntu EC2:
```bash
sudo apt update
curl -sS https://s3.amazonaws.com/amazoncloudwatchagent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb -o /tmp/cwagent.deb
sudo dpkg -i /tmp/cwagent.deb

sudo tee /opt/aws/amazon-cloudwatch-agent/bin/config.json >/dev/null <<'JSON'
{
  "agent": { "metrics_collection_interval": 60 },
  "metrics": { "append_dimensions": {"InstanceId": "${aws:InstanceId}"},
    "metrics_collected": { "mem": {"measurement": ["mem_used_percent"]} }
  },
  "logs": { "logs_collected": { "files": { "collect_list": [
    { "file_path": "/var/log/syslog", "log_group_name": "syslog", "log_stream_name": "{instance_id}" }
  ] } } }
}
JSON

sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -c file:/opt/aws/amazon-cloudwatch-agent/bin/config.json -s
```

IAM: Attach `CloudWatchAgentServerPolicy` to the instance role.

#### Terraform (Optional)
```hcl
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "ec2-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "300"
  statistic           = "Average"
  threshold           = "70"
  alarm_description   = "This metric monitors ec2 cpu utilization"
  dimensions = {
    InstanceId = var.instance_id
  }
}

resource "aws_cloudwatch_log_group" "syslog" {
  name              = "syslog"
  retention_in_days = 7
}
```

### Hands-On Exercise 🚀
- Install the agent and confirm /var/log/syslog entries appear in CloudWatch Logs.

### Troubleshooting Tips
- Agent start errors: missing IAM permissions.
- No logs: verify file paths and service status.

### Cleanup 🧹
```bash
aws cloudwatch delete-alarms --alarm-names "HighCPU-$INSTANCE_ID"
# Optionally stop agent or terminate instance if created for this lab
```

### Summary / Key Takeaways
- Observability with metrics and logs helps diagnose issues quickly.

### Next Steps
- Define infrastructure as code with Terraform.

### Mini Quiz ✅
1) What is a CloudWatch alarm’s purpose?  
2) Where do agent configs live on Ubuntu by default?
