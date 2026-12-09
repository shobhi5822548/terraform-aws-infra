output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "instance_id" {
  value = module.ec2.instance_id
}

output "public_ip" {
  value = module.ec2.public_ip
}

output "alb_dns_name" {
  value = try(module.alb[0].dns_name, null)
}

output "rds_endpoint" {
  value = try(module.rds[0].endpoint, null)
}

output "rds_master_user_secret_arn" {
  value = try(module.rds[0].master_user_secret_arn, null)
}

output "redis_endpoint" {
  value = try(module.elasticache[0].endpoint, null)
}
