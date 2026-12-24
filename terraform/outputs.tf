# VPC Outputs
# Confirms the VPC ID and IPv4 address range created in network.tf.
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

# Subnet Outputs
# Uses the splat expression ([*]) to return a list of both public and both private subnet IDs.
output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

# ECR Outputs
# Prints the repository URLs you will use to tag and push your frontend and backend Docker images.
output "frontend_repository_url" {
  description = "URL of the frontend ECR repository"
  value       = aws_ecr_repository.frontend.repository_url
}

output "backend_repository_url" {
  description = "URL of the backend ECR repository"
  value       = aws_ecr_repository.backend.repository_url
}

# ALB Outputs
# Exposes the public load balancer DNS endpoint and Route 53 hosted zone ID.
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.main.zone_id
}

# ECS Outputs
# Prints your cluster name and ARN for verifying Fargate deployments in AWS.
output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = aws_ecs_cluster.main.name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster"
  value       = aws_ecs_cluster.main.arn
}

# Jenkins Outputs
# Prints the static Elastic IP, EC2 instance ID, and direct port 8080 URL for Jenkins setup.
output "jenkins_master_public_ip" {
  description = "Public IP address of the Jenkins master instance"
  value       = aws_eip.jenkins_master.public_ip
}

output "jenkins_master_instance_id" {
  description = "Instance ID of the Jenkins master"
  value       = aws_instance.jenkins_master.id
}

output "jenkins_url" {
  description = "URL to access Jenkins"
  value       = "http://${aws_eip.jenkins_master.public_ip}:8080"
}

# Security Group Outputs
# Prints the firewall IDs for your Jenkins server and Application Load Balancer.
output "jenkins_security_group_id" {
  description = "ID of the Jenkins security group"
  value       = aws_security_group.jenkins.id
}

output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb.id
}

# IAM Role Outputs
# Prints the ARNs of the execution and task roles used by your Fargate task definitions.
output "ecs_task_execution_role_arn" {
  description = "ARN of the ECS task execution role"
  value       = aws_iam_role.ecs_task_execution_role.arn
}

output "ecs_task_role_arn" {
  description = "ARN of the ECS task role"
  value       = aws_iam_role.ecs_task_role.arn
}
