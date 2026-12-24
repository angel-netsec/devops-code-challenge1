# DevOps Code Challenge

## URLs
- Frontend: http://devops-challenge-alb-644881486.us-east-2.elb.amazonaws.com
- Backend API: http://devops-challenge-alb-644881486.us-east-2.elb.amazonaws.com/api/

## Setup
Requires an AWS account, AWS CLI, Terraform, Git and Docker.

## Terraform (us-east-2)
```
cd terraform
terraform init
terraform apply
```
Creates the network, ALB, ECR, ECS Fargate services and auto scaling.

## Jenkins
- Runs in Docker on EC2 (jenkins/jenkins:lts), with access to the Docker socket
- Credentials: github-creds, aws-creds
- A GitHub webhook starts the pipeline on each push to main
- Pipeline: build images, push to ECR, redeploy ECS

## Load Test and Scaling
- Command: siege -c 250 -t 10M against the frontend URL
- Peak CPU: FILL IN
- Tasks: started at FILL IN, peaked at FILL IN, ended at FILL IN
- Screenshots: final/artifacts/