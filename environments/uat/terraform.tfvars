project_name = "terraform-aws-infra"
environment  = "uat"
aws_region   = "ap-south-1"

instance_type        = "t3.small"
vpc_cidr             = "10.2.0.0/16"
public_subnet_cidr   = "10.2.1.0/24"
public_subnet_cidr_2 = "10.2.2.0/24"
private_subnet_cidrs = ["10.2.101.0/24", "10.2.102.0/24"]
allowed_cidr_blocks  = ["0.0.0.0/0"]

enable_alb         = false
enable_rds         = false
enable_elasticache = false
