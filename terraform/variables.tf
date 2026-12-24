# Region & Project Metadata
# Controls which AWS region deploys the stack and how every resource is named and tagged.
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-2" # Matches the us-east-2a/2b Availability Zones in network.tf
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "devops-challenge" # Prefix used across VPC, ECR, ECS, ALB, and IAM names
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production" # Applied to resource tags across the infrastructure
}

# Networking
# Defines the private IPv4 address space carved into public and private subnets in network.tf.
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16" # Provides 65,536 private IPs for subnet subdivision
}

# Container Ports & Image Overrides
# Ports must match the EXPOSE ports in your Dockerfiles (3000 for React, 8080 for Express).
variable "frontend_port" {
  description = "Port for frontend service"
  type        = number
  default     = 3000
}

variable "backend_port" {
  description = "Port for backend service"
  type        = number
  default     = 8080
}

variable "frontend_image" {
  description = "ECR image URI for frontend"
  type        = string
  default     = "" # Leave blank so ecs.tf falls back to your newly created ECR repository ':latest' tag
}

variable "backend_image" {
  description = "ECR image URI for backend"
  type        = string
  default     = "" # Leave blank so ecs.tf falls back to your newly created ECR repository ':latest' tag
}

# Fargate Task Sizing
# AWS Fargate requires valid paired CPU and memory combinations (512 CPU = 0.5 vCPU, 1024 MB = 1 GB).
variable "frontend_cpu" {
  description = "CPU units for frontend task"
  type        = number
  default     = 512
}

variable "frontend_memory" {
  description = "Memory for frontend task (MB)"
  type        = number
  default     = 1024
}

variable "backend_cpu" {
  description = "CPU units for backend task"
  type        = number
  default     = 512
}

variable "backend_memory" {
  description = "Memory for backend task (MB)"
  type        = number
  default     = 1024
}

# ECS Task Counts & Auto Scaling Thresholds
# Controls initial task count and the min/max bounds and CPU trigger used in autoscaling.tf.
variable "min_tasks" {
  description = "Minimum number of tasks"
  type        = number
  default     = 1
}

variable "desired_tasks" {
  description = "Desired number of tasks"
  type        = number
  default     = 1
}

variable "max_tasks" {
  description = "Maximum number of tasks"
  type        = number
  default     = 4
}

variable "cpu_threshold" {
  description = "CPU utilization threshold for auto scaling"
  type        = number
  default     = 50 # Scales tasks out when average CPU exceeds 50%
}
