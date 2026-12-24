# DevOps Code Challenge

## URLs
- Frontend: http://devops-challenge-alb-644881486.us-east-2.elb.amazonaws.com
- Backend API: http://devops-challenge-alb-644881486.us-east-2.elb.amazonaws.com/api/

## Setup
Requires an AWS account, AWS CLI, Terraform, Git and Docker.

## Terraform (us-east-2)
```bash
cd terraform        # folder with the .tf files
terraform init      # download the AWS provider
terraform plan      # preview the changes
terraform apply     # create the infrastructure
```
Creates the network, ALB, ECR, ECS Fargate services and auto scaling.

## Jenkins
<!-- Credentials are stored in Jenkins, never in this repo -->
- Runs in Docker on EC2 (jenkins/jenkins:lts), with access to the Docker socket
- Credentials: github-creds, aws-creds
- A GitHub webhook starts the pipeline on each push to main
- Pipeline: build images, push to ECR, redeploy ECS

## Load Test and Scaling
```bash
# 250 simulated users for 10 minutes
siege -c 250 -t 10M http://devops-challenge-alb-644881486.us-east-2.elb.amazonaws.com
```
<!-- Replace each FILL IN with your results -->
- Peak CPU: FILL IN
- Tasks: started at FILL IN, peaked at FILL IN, ended at FILL IN
- Screenshots: final/artifacts/