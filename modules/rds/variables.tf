variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC hosting the database"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs in at least two availability zones"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "RDS requires at least two private subnet IDs."
  }
}

variable "ec2_security_group_id" {
  description = "EC2 security group allowed to connect to PostgreSQL"
  type        = string
}

variable "instance_class" {
  description = "RDS DB instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Initial database storage size in GiB"
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum autoscaled database storage in GiB"
  type        = number
  default     = 100
}

variable "database_name" {
  description = "Initial PostgreSQL database name"
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "PostgreSQL master username; password is managed by RDS"
  type        = string
  default     = "appadmin"
}

variable "multi_az" {
  description = "Whether to deploy a standby DB instance in another AZ"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Number of days to retain automated backups"
  type        = number
  default     = 1
}

variable "deletion_protection" {
  description = "Whether to prevent accidental DB deletion"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot when destroying the database"
  type        = bool
  default     = true
}

variable "final_snapshot_identifier" {
  description = "Required final snapshot name when skip_final_snapshot is false"
  type        = string
  default     = ""
}
