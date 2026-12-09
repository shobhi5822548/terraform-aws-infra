variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC hosting the cache"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs in at least two availability zones"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "ElastiCache requires at least two private subnet IDs."
  }
}

variable "ec2_security_group_id" {
  description = "EC2 security group allowed to connect to Redis"
  type        = string
}

variable "node_type" {
  description = "ElastiCache node type"
  type        = string
  default     = "cache.t3.micro"
}
