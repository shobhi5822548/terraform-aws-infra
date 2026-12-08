variable "project_name" {
  description = "Project name used to name the scheduler resources"
  type        = string
}

variable "environment" {
  description = "Deployment environment used to name the scheduler resources"
  type        = string
}

variable "instance_id" {
  description = "ID of the EC2 instance to stop"
  type        = string
}

variable "instance_arn" {
  description = "ARN of the EC2 instance to stop"
  type        = string
}

variable "schedule_expression" {
  description = "EventBridge Scheduler expression"
  type        = string
}

variable "schedule_timezone" {
  description = "Timezone used to evaluate the schedule expression"
  type        = string
}
