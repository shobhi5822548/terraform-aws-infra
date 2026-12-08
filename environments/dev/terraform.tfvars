project_name = "terraform-aws-infra"

environment = "dev"

aws_region = "ap-south-1"

instance_type = "t3.micro"

vpc_cidr = "10.0.0.0/16"

public_subnet_cidr = "10.0.1.0/24"

allowed_cidr_blocks = ["0.0.0.0/0"]