#!/usr/bin/env bash
# Global cleanup script for Learn AWS Course
# Save instance IDs, SG IDs, etc., from your lessons and update this script accordingly.

set -euo pipefail

echo "🧹 Starting cleanup of AWS resources..."

# Example: terminate all instances tagged with course
aws ec2 describe-instances \
  --filters "Name=tag:Project,Values=LearnAWS" \
  --query "Reservations[].Instances[].InstanceId" \
  --output text | xargs -r aws ec2 terminate-instances --instance-ids

# Wait for terminations
echo "Waiting for instances to terminate..."
sleep 30

# Delete security groups (except default)
for SG in $(aws ec2 describe-security-groups --filters "Name=tag:Project,Values=LearnAWS" --query "SecurityGroups[].GroupId" --output text); do
  echo "Deleting security group $SG"
  aws ec2 delete-security-group --group-id "$SG" || true
done

# Delete S3 buckets (careful!)
for BUCKET in $(aws s3api list-buckets --query "Buckets[?contains(Name, 'learn-aws') || contains(Name, 'demo')].Name" --output text); do
  echo "Deleting S3 bucket $BUCKET"
  aws s3 rb "s3://$BUCKET" --force || true
done

# Delete RDS instances
for RDS in $(aws rds describe-db-instances --query "DBInstances[?contains(DBInstanceIdentifier, 'demo')].DBInstanceIdentifier" --output text); do
  echo "Deleting RDS instance $RDS"
  aws rds delete-db-instance --db-instance-identifier "$RDS" --skip-final-snapshot || true
done

# Delete DynamoDB tables
for TABLE in $(aws dynamodb list-tables --query "TableNames[?contains(@, 'Demo')]" --output text); do
  echo "Deleting DynamoDB table $TABLE"
  aws dynamodb delete-table --table-name "$TABLE" || true
done

# Delete ECS clusters
for CLUSTER in $(aws ecs list-clusters --query "clusterArns[?contains(@, 'demo')]" --output text); do
  echo "Deleting ECS cluster $CLUSTER"
  aws ecs delete-cluster --cluster "$CLUSTER" || true
done

# Delete EKS clusters
for CLUSTER in $(aws eks list-clusters --query "clusters[?contains(@, 'demo')]" --output text); do
  echo "Deleting EKS cluster $CLUSTER"
  eksctl delete cluster --name "$CLUSTER" --region $(aws configure get region) || true
done

# Delete CloudWatch alarms
aws cloudwatch describe-alarms --query "MetricAlarms[?contains(AlarmName, 'demo') || contains(AlarmName, 'HighCPU')].AlarmName" --output text | \
  xargs -r aws cloudwatch delete-alarms --alarm-names

echo "✅ Cleanup complete! Verify in the Console that all resources are deleted."
echo "💡 Tip: Check your billing dashboard in a few hours to confirm $0 charges."