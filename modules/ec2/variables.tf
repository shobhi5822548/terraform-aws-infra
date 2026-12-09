variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "ID of the subnet where the instance will be launched"
  type        = string
}

variable "security_group_id" {
  description = "ID of the security group attached to the instance"
  type        = string
}

variable "instance_profile_name" {
  description = "Name of the IAM instance profile attached to the instance"
  type        = string
}

variable "redis_endpoint" {
  description = "Optional ElastiCache Redis endpoint injected into the app environment"
  type        = string
  default     = ""
}

variable "rds_endpoint" {
  description = "Optional RDS endpoint injected into the app environment"
  type        = string
  default     = ""
}
