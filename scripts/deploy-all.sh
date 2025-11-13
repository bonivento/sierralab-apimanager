#!/bin/bash

# Deploy Complete Application
# Usage: ./scripts/deploy-all.sh [dev|prod]

set -e

ENVIRONMENT=${1:-dev}

echo "=========================================="
echo "Deploying SierraLab API Manager"
echo "Environment: $ENVIRONMENT"
echo "=========================================="

# Deploy infrastructure
echo ""
echo "Step 1: Deploying infrastructure with Terraform..."
cd infrastructure/environments/$ENVIRONMENT
terraform init
terraform apply -auto-approve
cd ../../..

echo ""
echo "Step 2: Deploying backend Lambda function..."
./scripts/deploy-backend.sh $ENVIRONMENT

echo ""
echo "Step 3: Deploying frontend to S3/CloudFront..."
./scripts/deploy-frontend.sh $ENVIRONMENT

echo ""
echo "=========================================="
echo "Deployment completed successfully!"
echo "=========================================="
echo ""
echo "Application URLs:"
cd infrastructure/environments/$ENVIRONMENT
echo "API: $(terraform output -raw api_gateway_url)"
echo "Frontend: $(terraform output -raw cloudfront_url)"
echo ""
echo "Cognito Configuration:"
echo "User Pool ID: $(terraform output -raw cognito_user_pool_id)"
echo "Client ID: $(terraform output -raw cognito_web_client_id)"
