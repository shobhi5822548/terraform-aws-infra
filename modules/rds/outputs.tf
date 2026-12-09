output "endpoint" {
  description = "RDS endpoint hostname"
  value       = aws_db_instance.this.address
}

output "port" {
  description = "PostgreSQL port"
  value       = aws_db_instance.this.port
}

output "database_name" {
  description = "Name of the initial database"
  value       = aws_db_instance.this.db_name
}

output "master_user_secret_arn" {
  description = "Secrets Manager ARN containing the RDS-managed master password"
  value       = one(aws_db_instance.this.master_user_secret[*].secret_arn)
}
