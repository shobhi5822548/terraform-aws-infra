project_name = "terraform-aws-infra"
environment  = "qa"
aws_region   = "ap-south-1"

instance_type        = "t3.micro"
vpc_cidr             = "10.1.0.0/16"
public_subnet_cidr   = "10.1.1.0/24"
public_subnet_cidr_2 = "10.1.2.0/24"
private_subnet_cidrs = ["10.1.101.0/24", "10.1.102.0/24"]
allowed_cidr_blocks  = ["0.0.0.0/0"]

enable_alb         = false
enable_rds         = false
enable_elasticache = false
