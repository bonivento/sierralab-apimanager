terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Backend configuration for state management
  # Uncomment and configure after creating S3 bucket and DynamoDB table for state locking
  # backend "s3" {
  #   bucket         = "sierralab-terraform-state-dev"
  #   key            = "apimanager/dev/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Networking Module
module "networking" {
  source = "../../modules/networking"

  project_name       = var.project_name
  environment        = var.environment
  aws_region         = var.aws_region
  vpc_cidr           = var.vpc_cidr
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 2)
  enable_nat_gateway = true
}

# Auth Module
module "auth" {
  source = "../../modules/auth"

  project_name              = var.project_name
  environment               = var.environment
  callback_urls             = var.cognito_callback_urls
  logout_urls               = var.cognito_logout_urls
  api_gateway_execution_arn = module.compute.api_gateway_execution_arn
}

# Database Module
module "database" {
  source = "../../modules/database"

  project_name           = var.project_name
  environment            = var.environment
  private_subnet_ids     = module.networking.private_subnet_ids
  rds_security_group_id  = module.networking.rds_security_group_id
  db_name                = var.db_name
  db_username            = var.db_username
  db_instance_count      = var.db_instance_count
  db_min_capacity        = var.db_min_capacity
  db_max_capacity        = var.db_max_capacity
}

# Storage Module
module "storage" {
  source = "../../modules/storage"

  project_name           = var.project_name
  environment            = var.environment
  cloudfront_price_class = var.cloudfront_price_class
}

# Compute Module
module "compute" {
  source = "../../modules/compute"

  project_name                       = var.project_name
  environment                        = var.environment
  private_subnet_ids                 = module.networking.private_subnet_ids
  lambda_security_group_id           = module.networking.lambda_security_group_id
  db_secret_arn                      = module.database.db_secret_arn
  dynamodb_table_arns = [
    module.database.dynamodb_form_definitions_table_arn,
    module.database.dynamodb_api_configurations_table_arn,
    module.database.dynamodb_data_quality_rules_table_arn,
    module.database.dynamodb_dashboard_configurations_table_arn
  ]
  form_definitions_table_name        = module.database.dynamodb_form_definitions_table_name
  api_configurations_table_name      = module.database.dynamodb_api_configurations_table_name
  data_quality_rules_table_name      = module.database.dynamodb_data_quality_rules_table_name
  dashboard_configurations_table_name = module.database.dynamodb_dashboard_configurations_table_name
  data_bucket_name                   = module.storage.data_bucket_name
  data_bucket_arn                    = module.storage.data_bucket_arn
  cognito_user_pool_id               = module.auth.user_pool_id
  cognito_user_pool_arn              = module.auth.user_pool_arn
  cognito_client_id                  = module.auth.web_client_id
}
