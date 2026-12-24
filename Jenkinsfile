pipeline {
    agent any

    environment {
        AWS_REGION     = "us-east-2"                 // Matches your Terraform deployment region (Ohio)
        FRONTEND_IMAGE = "devops-challenge-frontend" // Matches your frontend ECR repository name
        BACKEND_IMAGE  = "devops-challenge-backend"  // Matches your backend ECR repository name
        AWS_ACCOUNT_ID = "<YOUR_12_DIGIT_ACCOUNT_ID>" // Replace with your AWS Account ID
        ECS_CLUSTER    = "devops-challenge-cluster"  // Matches your ECS cluster name from ecs.tf
        FRONTEND_REPO  = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}about:sanitized{FRONTEND_IMAGE}"
        BACKEND_REPO   = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}about:sanitized{BACKEND_IMAGE}"
    }

    stages {
        stage('Checkout Code') {
            steps {
                // Pulls the latest code from your main branch using the GitHub PAT credential created in Step 4.9
                git branch: 'main',
                    credentialsId: 'github-creds',
                    url:  'https://github.com/angel-netsec/devops-code-challenge1.git'
            }
        }

        stage('Login to AWS ECR') {
            steps {
                // Uses your aws-creds IAM keys to fetch a temporary ECR login token for Docker
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: 'aws-creds',
                    accessKeyVariable: 'AWS_ACCESS_KEY_ID',
                    secretKeyVariable: 'AWS_SECRET_ACCESS_KEY'
                ]]) {
                    sh '''
                        aws ecr get-login-password --region $AWS_REGION \
                        | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_https://amazonaws.com
                    '''
                }
            }
        }

        stage('Build Frontend Docker Image') {
            steps {
                sh '''
                    cd frontend
                    docker build -t $FRONTEND_REPO:latest .
                '''
            }
        }

        stage('Build Backend Docker Image') {
            steps {
                sh '''
                    cd backend
                    docker build -t $BACKEND_REPO:latest .
                '''
            }
        }

        stage('Push Images to ECR') {
            steps {
                sh '''
                    docker push $FRONTEND_REPO:latest
                    docker push $BACKEND_REPO:latest
                '''
            }
        }

        stage('Register New ECS Task Definitions') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: 'aws-creds',
                    accessKeyVariable: 'AWS_ACCESS_KEY_ID',
                    secretKeyVariable: 'AWS_SECRET_ACCESS_KEY'
                ]]) {
                    sh '''
                        # Fetch current frontend task definition, strip read-only fields, and register a new revision
                        aws ecs describe-task-definition --task-definition devops-challenge-frontend --region $AWS_REGION \
                            --query 'taskDefinition.{family:family,networkMode:networkMode,requiresCompatibilities:requiresCompatibilities,cpu:cpu,memory:memory,executionRoleArn:executionRoleArn,taskRoleArn:taskRoleArn,containerDefinitions:containerDefinitions}' \
                            > frontend-task-def.json
                        aws ecs register-task-definition --cli-input-json file://frontend-task-def.json --region $AWS_REGION

                        # Fetch current backend task definition, strip read-only fields, and register a new revision
                        aws ecs describe-task-definition --task-definition devops-challenge-backend --region $AWS_REGION \
                            --query 'taskDefinition.{family:family,networkMode:networkMode,requiresCompatibilities:requiresCompatibilities,cpu:cpu,memory:memory,executionRoleArn:executionRoleArn,taskRoleArn:taskRoleArn,containerDefinitions:containerDefinitions}' \
                            > backend-task-def.json
                        aws ecs register-task-definition --cli-input-json file://backend-task-def.json --region $AWS_REGION
                    '''
                }
            }
        }

        stage('Update ECS Services') {
            steps {
                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: 'aws-creds',
                    accessKeyVariable: 'AWS_ACCESS_KEY_ID',
                    secretKeyVariable: 'AWS_SECRET_ACCESS_KEY'
                ]]) {
                    sh '''
                        # Force new ECS Fargate deployments so running tasks pull your newly pushed ECR images
                        aws ecs update-service --cluster $ECS_CLUSTER --service devops-challenge-frontend-service --task-definition devops-challenge-frontend --force-new-deployment --region $AWS_REGION
                        aws ecs update-service --cluster $ECS_CLUSTER --service devops-challenge-backend-service --task-definition devops-challenge-backend --force-new-deployment --region $AWS_REGION
                    '''
                }
            }
        }
    }
}
