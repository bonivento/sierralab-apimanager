#!/bin/bash

AWS_REGION=us-east-1
ENDPOINT=http://localhost:8000

export AWS_ACCESS_KEY_ID=local
export AWS_SECRET_ACCESS_KEY=local

echo "Creating DynamoDB tables for local development..."

# Form Definitions Table
echo "Creating form_definitions table..."
aws dynamodb create-table \
    --table-name sierralab-form-definitions-local \
    --attribute-definitions \
        AttributeName=form_id,AttributeType=S \
        AttributeName=version,AttributeType=N \
        AttributeName=tenant_id,AttributeType=S \
        AttributeName=created_at,AttributeType=S \
    --key-schema \
        AttributeName=form_id,KeyType=HASH \
        AttributeName=version,KeyType=RANGE \
    --global-secondary-indexes \
        IndexName=tenant-index,KeySchema=[{AttributeName=tenant_id,KeyType=HASH},{AttributeName=created_at,KeyType=RANGE}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url $ENDPOINT \
    --region $AWS_REGION \
    2>/dev/null && echo "✅ form_definitions created" || echo "⚠️  form_definitions already exists"

# API Configurations Table
echo "Creating api_configurations table..."
aws dynamodb create-table \
    --table-name sierralab-api-configurations-local \
    --attribute-definitions \
        AttributeName=api_id,AttributeType=S \
        AttributeName=form_id,AttributeType=S \
        AttributeName=tenant_id,AttributeType=S \
    --key-schema \
        AttributeName=api_id,KeyType=HASH \
    --global-secondary-indexes \
        IndexName=form-index,KeySchema=[{AttributeName=form_id,KeyType=HASH}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
        IndexName=tenant-index,KeySchema=[{AttributeName=tenant_id,KeyType=HASH}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url $ENDPOINT \
    --region $AWS_REGION \
    2>/dev/null && echo "✅ api_configurations created" || echo "⚠️  api_configurations already exists"

# Data Quality Rules Table
echo "Creating data_quality_rules table..."
aws dynamodb create-table \
    --table-name sierralab-data-quality-rules-local \
    --attribute-definitions \
        AttributeName=rule_id,AttributeType=S \
        AttributeName=form_id,AttributeType=S \
        AttributeName=column_name,AttributeType=S \
    --key-schema \
        AttributeName=rule_id,KeyType=HASH \
    --global-secondary-indexes \
        IndexName=form-index,KeySchema=[{AttributeName=form_id,KeyType=HASH},{AttributeName=column_name,KeyType=RANGE}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url $ENDPOINT \
    --region $AWS_REGION \
    2>/dev/null && echo "✅ data_quality_rules created" || echo "⚠️  data_quality_rules already exists"

# Dashboard Configurations Table
echo "Creating dashboard_configurations table..."
aws dynamodb create-table \
    --table-name sierralab-dashboard-configurations-local \
    --attribute-definitions \
        AttributeName=dashboard_id,AttributeType=S \
        AttributeName=user_id,AttributeType=S \
        AttributeName=tenant_id,AttributeType=S \
    --key-schema \
        AttributeName=dashboard_id,KeyType=HASH \
    --global-secondary-indexes \
        IndexName=user-index,KeySchema=[{AttributeName=user_id,KeyType=HASH}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
        IndexName=tenant-index,KeySchema=[{AttributeName=tenant_id,KeyType=HASH}],Projection={ProjectionType=ALL},ProvisionedThroughput={ReadCapacityUnits=5,WriteCapacityUnits=5} \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --endpoint-url $ENDPOINT \
    --region $AWS_REGION \
    2>/dev/null && echo "✅ dashboard_configurations created" || echo "⚠️  dashboard_configurations already exists"

echo ""
echo "✨ DynamoDB local setup complete!"
echo "📊 View tables at http://localhost:8001"
echo ""
echo "To verify tables were created, run:"
echo "aws dynamodb list-tables --endpoint-url http://localhost:8000 --region us-east-1"
