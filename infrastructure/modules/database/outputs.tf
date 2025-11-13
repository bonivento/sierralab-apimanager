output "rds_cluster_endpoint" {
  description = "RDS cluster endpoint"
  value       = aws_rds_cluster.postgresql.endpoint
}

output "rds_cluster_reader_endpoint" {
  description = "RDS cluster reader endpoint"
  value       = aws_rds_cluster.postgresql.reader_endpoint
}

output "rds_cluster_id" {
  description = "RDS cluster identifier"
  value       = aws_rds_cluster.postgresql.id
}

output "rds_cluster_arn" {
  description = "RDS cluster ARN"
  value       = aws_rds_cluster.postgresql.arn
}

output "db_name" {
  description = "Database name"
  value       = aws_rds_cluster.postgresql.database_name
}

output "db_port" {
  description = "Database port"
  value       = 5432
}

output "db_secret_arn" {
  description = "ARN of the secret containing database credentials"
  value       = aws_secretsmanager_secret.db_password.arn
}

output "dynamodb_form_definitions_table_name" {
  description = "DynamoDB table name for form definitions"
  value       = aws_dynamodb_table.form_definitions.name
}

output "dynamodb_form_definitions_table_arn" {
  description = "DynamoDB table ARN for form definitions"
  value       = aws_dynamodb_table.form_definitions.arn
}

output "dynamodb_api_configurations_table_name" {
  description = "DynamoDB table name for API configurations"
  value       = aws_dynamodb_table.api_configurations.name
}

output "dynamodb_api_configurations_table_arn" {
  description = "DynamoDB table ARN for API configurations"
  value       = aws_dynamodb_table.api_configurations.arn
}

output "dynamodb_data_quality_rules_table_name" {
  description = "DynamoDB table name for data quality rules"
  value       = aws_dynamodb_table.data_quality_rules.name
}

output "dynamodb_data_quality_rules_table_arn" {
  description = "DynamoDB table ARN for data quality rules"
  value       = aws_dynamodb_table.data_quality_rules.arn
}

output "dynamodb_dashboard_configurations_table_name" {
  description = "DynamoDB table name for dashboard configurations"
  value       = aws_dynamodb_table.dashboard_configurations.name
}

output "dynamodb_dashboard_configurations_table_arn" {
  description = "DynamoDB table ARN for dashboard configurations"
  value       = aws_dynamodb_table.dashboard_configurations.arn
}

output "rds_kms_key_id" {
  description = "KMS key ID for RDS encryption"
  value       = aws_kms_key.rds.key_id
}

output "dynamodb_kms_key_id" {
  description = "KMS key ID for DynamoDB encryption"
  value       = aws_kms_key.dynamodb.key_id
}
