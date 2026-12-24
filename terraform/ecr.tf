# ECR Repositories
# Hosts your Docker images in AWS so Fargate tasks can pull them during deployment.
resource "aws_ecr_repository" "frontend" {
  name                 = "${var.project_name}-frontend"
  image_tag_mutability = "MUTABLE" # Allows reusing tags (like 'latest') when pushing updated builds

  image_scanning_configuration {
    scan_on_push = true # Automatically scans new images for security vulnerabilities on push
  }

  tags = {
    Name        = "${var.project_name}-frontend-repo"
    Environment = var.environment
  }
}

resource "aws_ecr_repository" "backend" {
  name                 = "${var.project_name}-backend"
  image_tag_mutability = "MUTABLE" # Allows reusing tags (like 'latest') when pushing updated builds

  image_scanning_configuration {
    scan_on_push = true # Automatically scans new images for security vulnerabilities on push
  }

  tags = {
    Name        = "${var.project_name}-backend-repo"
    Environment = var.environment
  }
}

# ECR Lifecycle Policy
# Automatically expires older versioned images so storage costs don't build up over time.
resource "aws_ecr_lifecycle_policy" "frontend" {
  repository = aws_ecr_repository.frontend.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 5 images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"] # Applies cleanup to version-tagged images (e.g., v1, v2)
          countType     = "imageCountMoreThan"
          countNumber   = 5 # Deletes older images once more than 5 matching tags exist
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

resource "aws_ecr_lifecycle_policy" "backend" {
  repository = aws_ecr_repository.backend.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 5 images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"]
          countType     = "imageCountMoreThan"
          countNumber   = 5
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
