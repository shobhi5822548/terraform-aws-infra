variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "aws_region" {
  description = "AWS region for the deployment"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
}

variable "public_subnet_cidr_2" {
  description = "CIDR block for the second public subnet"
  type        = string
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the two private subnets"
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access the application port"
  type        = list(string)
}

variable "ssh_cidr_blocks" {
  description = "CIDR blocks allowed to access SSH; empty by default when using SSM"
  type        = list(string)
  default     = []
}

variable "enable_alb" {
  description = "Whether to create the Application Load Balancer"
  type        = bool
  default     = false
}

variable "alb_allowed_cidr_blocks" {
  description = "CIDR blocks allowed to reach the ALB listener"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enable_rds" {
  description = "Whether to create the RDS database"
  type        = bool
  default     = false
}

variable "rds_instance_class" {
  description = "RDS DB instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "rds_multi_az" {
  description = "Whether RDS should use Multi-AZ standby"
  type        = bool
  default     = false
}

variable "rds_backup_retention_period" {
  description = "RDS automated backup retention in days"
  type        = number
  default     = 1
}

variable "rds_deletion_protection" {
  description = "Protect the RDS database from accidental deletion"
  type        = bool
  default     = false
}

variable "rds_skip_final_snapshot" {
  description = "Skip the RDS final snapshot on deletion"
  type        = bool
  default     = true
}

variable "rds_final_snapshot_identifier" {
  description = "Name of the final RDS snapshot when snapshots are enabled"
  type        = string
  default     = ""
}

variable "enable_elasticache" {
  description = "Whether to create the Redis cache"
  type        = bool
  default     = false
}

variable "cache_node_type" {
  description = "ElastiCache Redis node type"
  type        = string
  default     = "cache.t3.micro"
}
