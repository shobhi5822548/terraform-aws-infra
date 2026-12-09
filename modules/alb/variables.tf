variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC hosting the load balancer and target"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs in at least two availability zones"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "An application load balancer requires at least two public subnet IDs."
  }
}

variable "instance_id" {
  description = "EC2 instance ID registered in the target group"
  type        = string
}

variable "instance_security_group_id" {
  description = "EC2 security group ID that receives traffic from the ALB"
  type        = string
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to reach the ALB listener"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "listener_port" {
  description = "HTTP listener port"
  type        = number
  default     = 80
}

variable "target_port" {
  description = "Application port on the EC2 target"
  type        = number
  default     = 5000
}

variable "health_check_path" {
  description = "HTTP path used by the target group health check"
  type        = string
  default     = "/"
}
