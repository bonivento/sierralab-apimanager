#!/bin/bash

# Deploy Backend Lambda Function
# Usage: ./scripts/deploy-backend.sh [dev|prod]

set -e

ENVIRONMENT=${1:-dev}

echo "Deploying backend to $ENVIRONMENT environment..."

# Navigate to backend directory
cd backend

# Install dependencies
echo "Installing dependencies..."
pip install -r requirements.txt -t package/

# Copy source code
echo "Copying source code..."
cp -r src/* package/

# Create deployment package
echo "Creating deployment package..."
cd package
zip -r ../lambda-function.zip . -q
cd ..

# Clean up
rm -rf package

# Update Lambda function
echo "Updating Lambda function..."
aws lambda update-function-code \
    --function-name sierralab-apimanager-api-${ENVIRONMENT} \
    --zip-file fileb://lambda-function.zip \
    --region us-east-1

# Wait for update to complete
echo "Waiting for Lambda update to complete..."
aws lambda wait function-updated \
    --function-name sierralab-apimanager-api-${ENVIRONMENT} \
    --region us-east-1

echo "Backend deployed successfully!"

# Clean up zip file
rm lambda-function.zip

cd ..
