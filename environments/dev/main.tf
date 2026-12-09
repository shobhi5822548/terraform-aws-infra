module "vpc" {
  source = "../../modules/vpc"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidr   = var.public_subnet_cidr
  public_subnet_cidr_2 = var.public_subnet_cidr_2
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "security_group" {
  source = "../../modules/security-group"

  project_name        = var.project_name
  environment         = var.environment
  vpc_id              = module.vpc.vpc_id
  allowed_cidr_blocks = var.enable_alb ? [] : var.allowed_cidr_blocks
  ssh_cidr_blocks     = var.ssh_cidr_blocks
}

module "iam" {
  source = "../../modules/iam"

  project_name = var.project_name
  environment  = var.environment
}

module "ec2" {
  source = "../../modules/ec2"

  project_name          = var.project_name
  environment           = var.environment
  instance_type         = var.instance_type
  subnet_id             = module.vpc.subnet_id
  security_group_id     = module.security_group.sg_id
  instance_profile_name = module.iam.instance_profile_name
  redis_endpoint        = try(module.elasticache[0].endpoint, "")
  rds_endpoint          = try(module.rds[0].endpoint, "")
}

module "alb" {
  count  = var.enable_alb ? 1 : 0
  source = "../../modules/alb"

  project_name               = var.project_name
  environment                = var.environment
  vpc_id                     = module.vpc.vpc_id
  public_subnet_ids          = module.vpc.public_subnet_ids
  instance_id                = module.ec2.instance_id
  instance_security_group_id = module.security_group.sg_id
  allowed_cidr_blocks        = var.alb_allowed_cidr_blocks
}

module "rds" {
  count  = var.enable_rds ? 1 : 0
  source = "../../modules/rds"

  project_name              = var.project_name
  environment               = var.environment
  vpc_id                    = module.vpc.vpc_id
  private_subnet_ids        = module.vpc.private_subnet_ids
  ec2_security_group_id     = module.security_group.sg_id
  instance_class            = var.rds_instance_class
  multi_az                  = var.rds_multi_az
  backup_retention_period   = var.rds_backup_retention_period
  deletion_protection       = var.rds_deletion_protection
  skip_final_snapshot       = var.rds_skip_final_snapshot
  final_snapshot_identifier = var.rds_final_snapshot_identifier
}

module "elasticache" {
  count  = var.enable_elasticache ? 1 : 0
  source = "../../modules/elasticache"

  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  ec2_security_group_id = module.security_group.sg_id
  node_type             = var.cache_node_type
}
