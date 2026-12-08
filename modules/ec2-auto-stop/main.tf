resource "aws_iam_role" "scheduler" {
  name = "${var.project_name}-${var.environment}-ec2-auto-stop"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Principal = {
          Service = "scheduler.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "stop_instance" {
  name = "${var.project_name}-${var.environment}-stop-instance"
  role = aws_iam_role.scheduler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ec2:StopInstances"]
        Resource = var.instance_arn
      }
    ]
  })
}

resource "aws_scheduler_schedule" "stop_instance" {
  name                         = "${var.project_name}-${var.environment}-ec2-auto-stop"
  description                  = "Stop the Terraform-managed EC2 instance"
  schedule_expression          = var.schedule_expression
  schedule_expression_timezone = var.schedule_timezone

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ec2:stopInstances"
    role_arn = aws_iam_role.scheduler.arn
    input = jsonencode({
      InstanceIds = [var.instance_id]
    })
  }
}
