#!/bin/bash

# Deploy Frontend to S3 and CloudFront
# Usage: ./scripts/deploy-frontend.sh [dev|prod]

set -e

ENVIRONMENT=${1:-dev}

echo "Deploying frontend to $ENVIRONMENT environment..."

# Get bucket name and CloudFront distribution ID from Terraform outputs
cd infrastructure/environments/$ENVIRONMENT

BUCKET_NAME=$(terraform output -raw frontend_bucket_name)
DISTRIBUTION_ID=$(terraform output -raw cloudfront_distribution_id)

cd ../../../

# Navigate to frontend directory
cd frontend

# Install dependencies
echo "Installing dependencies..."
npm install

# Build application
echo "Building application..."
npm run build

# Sync to S3
echo "Uploading to S3..."
aws s3 sync dist/ s3://${BUCKET_NAME}/ --delete

# Create CloudFront invalidation
echo "Invalidating CloudFront cache..."
INVALIDATION_ID=$(aws cloudfront create-invalidation \
    --distribution-id ${DISTRIBUTION_ID} \
    --paths "/*" \
    --query 'Invalidation.Id' \
    --output text)

echo "CloudFront invalidation created: $INVALIDATION_ID"
echo "Frontend deployed successfully!"
echo "URL: $(cd ../infrastructure/environments/$ENVIRONMENT && terraform output -raw cloudfront_url)"

cd ..
