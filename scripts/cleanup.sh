#!/bin/bash
# Cleanup script for AWS Data Visualization Pipeline

echo "Deleting DynamoDB table..."
aws dynamodb delete-table --table-name MyTasksTable

echo "Emptying S3 spill bucket..."
aws s3 rm s3://YOUR_SPILL_BUCKET_NAME --recursive

echo "Deleting Athena data source..."
aws athena delete-data-catalog --name mydynamodb

echo "Cleanup complete. Remember to cancel your QuickSight subscription manually."
echo "https://us-east-1.quicksight.aws.amazon.com/sn/console/unsubscribe"
