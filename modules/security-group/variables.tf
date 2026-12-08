variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the security group will be created"
  type        = string
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to reach the application on port 5000"
  type        = list(string)
}

variable "ssh_cidr_blocks" {
  description = "CIDR blocks allowed to reach SSH on port 22"
  type        = list(string)
  default     = []
}
