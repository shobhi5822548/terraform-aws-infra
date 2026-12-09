resource "aws_elasticache_subnet_group" "this" {
  name        = "${var.project_name}-${var.environment}-cache-subnets"
  description = "Private subnets for the ${var.environment} Redis cache"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name        = "${var.project_name}-${var.environment}-cache-subnets"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_security_group" "this" {
  name        = "${var.project_name}-${var.environment}-redis-sg"
  description = "Allow Redis traffic from application EC2 instances"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Redis from application instances"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [var.ec2_security_group_id]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-redis-sg"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_elasticache_cluster" "this" {
  cluster_id         = substr(replace(lower("${var.project_name}-${var.environment}-redis"), "_", "-"), 0, 50)
  engine             = "redis"
  node_type          = var.node_type
  num_cache_nodes    = 1
  port               = 6379
  subnet_group_name  = aws_elasticache_subnet_group.this.name
  security_group_ids = [aws_security_group.this.id]

  tags = {
    Name        = "${var.project_name}-${var.environment}-redis"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
