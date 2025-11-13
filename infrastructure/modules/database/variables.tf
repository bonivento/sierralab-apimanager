variable "project_name" {
  description = "Project name to be used in resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, prod)"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for RDS"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "Security group ID for RDS"
  type        = string
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "apimanager"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "dbadmin"
}

variable "db_instance_count" {
  description = "Number of RDS instances in the cluster"
  type        = number
  default     = 1
}

variable "db_min_capacity" {
  description = "Minimum ACU (Aurora Capacity Units) for serverless v2"
  type        = number
  default     = 0.5
}

variable "db_max_capacity" {
  description = "Maximum ACU (Aurora Capacity Units) for serverless v2"
  type        = number
  default     = 2
}
