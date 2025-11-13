output "vpc_id" {
  description = "VPC ID"
  value       = module.networking.vpc_id
}

output "api_gateway_url" {
  description = "API Gateway URL"
  value       = module.compute.api_gateway_invoke_url
}

output "cloudfront_url" {
  description = "CloudFront URL for frontend"
  value       = module.storage.cloudfront_url
}

output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.auth.user_pool_id
}

output "cognito_web_client_id" {
  description = "Cognito Web Client ID"
  value       = module.auth.web_client_id
}

output "cognito_identity_pool_id" {
  description = "Cognito Identity Pool ID"
  value       = module.auth.identity_pool_id
}

output "rds_endpoint" {
  description = "RDS cluster endpoint"
  value       = module.database.rds_cluster_endpoint
}

output "frontend_bucket_name" {
  description = "Frontend S3 bucket name"
  value       = module.storage.frontend_bucket_name
}

output "data_bucket_name" {
  description = "Data S3 bucket name"
  value       = module.storage.data_bucket_name
}

output "lambda_function_name" {
  description = "Lambda function name"
  value       = module.compute.lambda_function_name
}

output "form_definitions_table" {
  description = "DynamoDB table name for form definitions"
  value       = module.database.dynamodb_form_definitions_table_name
}

output "api_configurations_table" {
  description = "DynamoDB table name for API configurations"
  value       = module.database.dynamodb_api_configurations_table_name
}

output "data_quality_rules_table" {
  description = "DynamoDB table name for data quality rules"
  value       = module.database.dynamodb_data_quality_rules_table_name
}

output "dashboard_configurations_table" {
  description = "DynamoDB table name for dashboard configurations"
  value       = module.database.dynamodb_dashboard_configurations_table_name
}

# Output for environment configuration
output "environment_config" {
  description = "Complete environment configuration for application"
  value = {
    api_url                  = module.compute.api_gateway_invoke_url
    frontend_url             = module.storage.cloudfront_url
    cognito_user_pool_id     = module.auth.user_pool_id
    cognito_web_client_id    = module.auth.web_client_id
    cognito_identity_pool_id = module.auth.identity_pool_id
    aws_region               = var.aws_region
  }
  sensitive = false
}
