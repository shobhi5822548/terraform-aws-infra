project_name         = "terraform-aws-infra"
environment          = "prod"
aws_region           = "ap-south-1"
instance_type        = "t3.large"
vpc_cidr             = "10.100.0.0/16"
public_subnet_cidr   = "10.100.1.0/24"
public_subnet_cidr_2 = "10.100.2.0/24"
private_subnet_cidrs = ["10.100.101.0/24", "10.100.102.0/24"]

allowed_cidr_blocks = []

enable_alb         = false
enable_rds         = false
enable_elasticache = false

rds_instance_class            = "db.t3.small"
rds_multi_az                  = true
rds_backup_retention_period   = 7
rds_deletion_protection       = true
rds_skip_final_snapshot       = false
rds_final_snapshot_identifier = "terraform-aws-infra-prod-final"
cache_node_type               = "cache.t3.small"