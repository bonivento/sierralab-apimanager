# DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group-${var.environment}"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name        = "${var.project_name}-db-subnet-group-${var.environment}"
    Environment = var.environment
  }
}

# RDS PostgreSQL - Aurora Serverless v2 (pay per use, auto-scaling)
resource "aws_rds_cluster" "postgresql" {
  cluster_identifier      = "${var.project_name}-postgres-${var.environment}"
  engine                  = "aurora-postgresql"
  engine_mode             = "provisioned"
  engine_version          = "15.3"
  database_name           = var.db_name
  master_username         = var.db_username
  master_password         = random_password.db_password.result

  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [var.rds_security_group_id]

  # Backup configuration
  backup_retention_period = var.environment == "prod" ? 30 : 7
  preferred_backup_window = "03:00-04:00"

  # Maintenance
  preferred_maintenance_window = "mon:04:00-mon:05:00"

  # Encryption
  storage_encrypted = true
  kms_key_id        = aws_kms_key.rds.arn

  # Deletion protection
  deletion_protection = var.environment == "prod" ? true : false
  skip_final_snapshot = var.environment == "prod" ? false : true
  final_snapshot_identifier = var.environment == "prod" ? "${var.project_name}-postgres-final-snapshot-${var.environment}-${formatdate("YYYY-MM-DD-hhmm", timestamp())}" : null

  # Enable enhanced monitoring
  enabled_cloudwatch_logs_exports = ["postgresql"]

  # Serverless v2 scaling
  serverlessv2_scaling_configuration {
    max_capacity = var.db_max_capacity
    min_capacity = var.db_min_capacity
  }

  tags = {
    Name        = "${var.project_name}-postgres-cluster-${var.environment}"
    Environment = var.environment
    Project     = var.project_name
  }
}

# RDS Cluster Instance (Serverless v2)
resource "aws_rds_cluster_instance" "postgresql" {
  count              = var.db_instance_count
  identifier         = "${var.project_name}-postgres-${var.environment}-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.postgresql.id
  instance_class     = "db.serverless"
  engine             = aws_rds_cluster.postgresql.engine
  engine_version     = aws_rds_cluster.postgresql.engine_version

  performance_insights_enabled = true
  monitoring_interval          = 60
  monitoring_role_arn          = aws_iam_role.rds_monitoring.arn

  tags = {
    Name        = "${var.project_name}-postgres-instance-${var.environment}-${count.index + 1}"
    Environment = var.environment
  }
}

# Random password for database
resource "random_password" "db_password" {
  length  = 32
  special = true
}

# Store database password in Secrets Manager
resource "aws_secretsmanager_secret" "db_password" {
  name = "${var.project_name}-db-password-${var.environment}-${random_string.secret_suffix.result}"

  tags = {
    Name        = "${var.project_name}-db-password-${var.environment}"
    Environment = var.environment
  }
}

resource "random_string" "secret_suffix" {
  length  = 8
  special = false
  upper   = false
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
    engine   = "postgres"
    host     = aws_rds_cluster.postgresql.endpoint
    port     = 5432
    dbname   = var.db_name
  })
}

# KMS Key for RDS encryption
resource "aws_kms_key" "rds" {
  description             = "KMS key for RDS encryption"
  deletion_window_in_days = var.environment == "prod" ? 30 : 7
  enable_key_rotation     = true

  tags = {
    Name        = "${var.project_name}-rds-kms-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_kms_alias" "rds" {
  name          = "alias/${var.project_name}-rds-${var.environment}"
  target_key_id = aws_kms_key.rds.key_id
}

# IAM Role for RDS Enhanced Monitoring
resource "aws_iam_role" "rds_monitoring" {
  name = "${var.project_name}-rds-monitoring-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.project_name}-rds-monitoring-role-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# DynamoDB Tables

# Table for Form Definitions
resource "aws_dynamodb_table" "form_definitions" {
  name         = "${var.project_name}-form-definitions-${var.environment}"
  billing_mode = "PAY_PER_REQUEST" # On-demand pricing
  hash_key     = "form_id"
  range_key    = "version"

  attribute {
    name = "form_id"
    type = "S"
  }

  attribute {
    name = "version"
    type = "N"
  }

  attribute {
    name = "tenant_id"
    type = "S"
  }

  attribute {
    name = "created_at"
    type = "S"
  }

  # GSI for querying by tenant
  global_secondary_index {
    name            = "tenant-index"
    hash_key        = "tenant_id"
    range_key       = "created_at"
    projection_type = "ALL"
  }

  # Point-in-time recovery
  point_in_time_recovery {
    enabled = var.environment == "prod"
  }

  # Server-side encryption
  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.dynamodb.arn
  }

  # TTL
  ttl {
    enabled        = true
    attribute_name = "ttl"
  }

  tags = {
    Name        = "${var.project_name}-form-definitions-${var.environment}"
    Environment = var.environment
  }
}

# Table for API Configurations
resource "aws_dynamodb_table" "api_configurations" {
  name         = "${var.project_name}-api-configurations-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "api_id"

  attribute {
    name = "api_id"
    type = "S"
  }

  attribute {
    name = "form_id"
    type = "S"
  }

  attribute {
    name = "tenant_id"
    type = "S"
  }

  # GSI for querying by form
  global_secondary_index {
    name            = "form-index"
    hash_key        = "form_id"
    projection_type = "ALL"
  }

  # GSI for querying by tenant
  global_secondary_index {
    name            = "tenant-index"
    hash_key        = "tenant_id"
    projection_type = "ALL"
  }

  point_in_time_recovery {
    enabled = var.environment == "prod"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.dynamodb.arn
  }

  tags = {
    Name        = "${var.project_name}-api-configurations-${var.environment}"
    Environment = var.environment
  }
}

# Table for Data Quality Rules
resource "aws_dynamodb_table" "data_quality_rules" {
  name         = "${var.project_name}-data-quality-rules-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "rule_id"

  attribute {
    name = "rule_id"
    type = "S"
  }

  attribute {
    name = "form_id"
    type = "S"
  }

  attribute {
    name = "column_name"
    type = "S"
  }

  # GSI for querying by form
  global_secondary_index {
    name            = "form-index"
    hash_key        = "form_id"
    range_key       = "column_name"
    projection_type = "ALL"
  }

  point_in_time_recovery {
    enabled = var.environment == "prod"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.dynamodb.arn
  }

  tags = {
    Name        = "${var.project_name}-data-quality-rules-${var.environment}"
    Environment = var.environment
  }
}

# Table for Dashboard Configurations
resource "aws_dynamodb_table" "dashboard_configurations" {
  name         = "${var.project_name}-dashboard-configurations-${var.environment}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "dashboard_id"

  attribute {
    name = "dashboard_id"
    type = "S"
  }

  attribute {
    name = "user_id"
    type = "S"
  }

  attribute {
    name = "tenant_id"
    type = "S"
  }

  # GSI for querying by user
  global_secondary_index {
    name            = "user-index"
    hash_key        = "user_id"
    projection_type = "ALL"
  }

  # GSI for querying by tenant
  global_secondary_index {
    name            = "tenant-index"
    hash_key        = "tenant_id"
    projection_type = "ALL"
  }

  point_in_time_recovery {
    enabled = var.environment == "prod"
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = aws_kms_key.dynamodb.arn
  }

  tags = {
    Name        = "${var.project_name}-dashboard-configurations-${var.environment}"
    Environment = var.environment
  }
}

# KMS Key for DynamoDB encryption
resource "aws_kms_key" "dynamodb" {
  description             = "KMS key for DynamoDB encryption"
  deletion_window_in_days = var.environment == "prod" ? 30 : 7
  enable_key_rotation     = true

  tags = {
    Name        = "${var.project_name}-dynamodb-kms-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_kms_alias" "dynamodb" {
  name          = "alias/${var.project_name}-dynamodb-${var.environment}"
  target_key_id = aws_kms_key.dynamodb.key_id
}
