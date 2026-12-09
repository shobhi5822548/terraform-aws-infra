output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets"
  value       = [aws_subnet.public.id, aws_subnet.public_2.id]
}

output "private_subnet_ids" {
  description = "IDs of the two isolated private subnets"
  value       = aws_subnet.private[*].id
}
