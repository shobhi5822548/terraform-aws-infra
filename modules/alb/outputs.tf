output "dns_name" {
  description = "DNS name of the application load balancer"
  value       = aws_lb.this.dns_name
}

output "arn" {
  description = "ARN of the application load balancer"
  value       = aws_lb.this.arn
}

output "target_group_arn" {
  description = "ARN of the application target group"
  value       = aws_lb_target_group.this.arn
}
