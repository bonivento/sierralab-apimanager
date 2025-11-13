variable "project_name" {
  description = "Project name to be used in resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for Lambda"
  type        = list(string)
}

variable "lambda_security_group_id" {
  description = "Security group ID for Lambda"
  type        = string
}

variable "db_secret_arn" {
  description = "ARN of the secret containing database credentials"
  type        = string
}

variable "dynamodb_table_arns" {
  description = "List of DynamoDB table ARNs"
  type        = list(string)
}

variable "form_definitions_table_name" {
  description = "DynamoDB table name for form definitions"
  type        = string
}

variable "api_configurations_table_name" {
  description = "DynamoDB table name for API configurations"
  type        = string
}

variable "data_quality_rules_table_name" {
  description = "DynamoDB table name for data quality rules"
  type        = string
}

variable "dashboard_configurations_table_name" {
  description = "DynamoDB table name for dashboard configurations"
  type        = string
}

variable "data_bucket_name" {
  description = "S3 bucket name for data storage"
  type        = string
}

variable "data_bucket_arn" {
  description = "S3 bucket ARN for data storage"
  type        = string
}

variable "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  type        = string
}

variable "cognito_user_pool_arn" {
  description = "Cognito User Pool ARN"
  type        = string
}

variable "cognito_client_id" {
  description = "Cognito User Pool Client ID"
  type        = string
}
