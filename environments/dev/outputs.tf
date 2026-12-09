output "vpc_id" {
  description = "ID of the development VPC"
  value       = module.vpc.vpc_id
}

output "subnet_id" {
  description = "ID of the public subnet"
  value       = module.vpc.subnet_id
}

output "security_group_id" {
  description = "ID of the EC2 security group"
  value       = module.security_group.sg_id
}

output "instance_profile_name" {
  description = "Name of the EC2 instance profile"
  value       = module.iam.instance_profile_name
}

output "public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = module.ec2.public_ip
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = module.ec2.instance_id
}

output "alb_dns_name" {
  description = "DNS name of the ALB when enabled"
  value       = try(module.alb[0].dns_name, null)
}

output "rds_endpoint" {
  description = "RDS endpoint hostname when enabled"
  value       = try(module.rds[0].endpoint, null)
}

output "rds_master_user_secret_arn" {
  description = "RDS-managed master secret ARN when RDS is enabled"
  value       = try(module.rds[0].master_user_secret_arn, null)
}

output "redis_endpoint" {
  description = "ElastiCache Redis endpoint when enabled"
  value       = try(module.elasticache[0].endpoint, null)
}

output "redis_port" {
  description = "ElastiCache Redis port when enabled"
  value       = try(module.elasticache[0].port, null)
}
