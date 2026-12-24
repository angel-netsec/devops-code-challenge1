# Application Load Balancer
# Public entry point that receives internet HTTP traffic and distributes it across your ECS tasks.
resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = false # Public-facing load balancer accessible from the internet
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id # Placed in public subnets so internet traffic can reach it

  enable_deletion_protection = false # Lets 'terraform destroy' delete the ALB cleanly when finished

  tags = {
    Name        = "${var.project_name}-alb"
    Environment = var.environment
  }
}

# ALB Target Group for Frontend
# Routes traffic to frontend Fargate task IPs and verifies container health on '/'.
resource "aws_lb_target_group" "frontend" {
  name        = "${var.project_name}-frontend-tg"
  port        = var.frontend_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip" # Required for Fargate tasks using 'awsvpc' networking

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200" # Expects an HTTP 200 OK response to mark the container healthy
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = {
    Name        = "${var.project_name}-frontend-tg"
    Environment = var.environment
  }
}

# ALB Target Group for Backend
# Routes API traffic to backend Fargate task IPs and monitors health via '/health'.
resource "aws_lb_target_group" "backend" {
  name        = "${var.project_name}-backend-tg"
  port        = var.backend_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip" # Required for Fargate tasks using 'awsvpc' networking

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = {
    Name        = "${var.project_name}-backend-tg"
    Environment = var.environment
  }
}

# ALB Listener
# Listens on HTTP port 80 and sends all default web requests to the frontend target group.
resource "aws_lb_listener" "frontend" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }
}

# ALB Listener Rule for Backend API
# Intercepts any request matching '/api/*' and forwards it to the backend target group instead.
resource "aws_lb_listener_rule" "backend" {
  listener_arn = aws_lb_listener.frontend.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }

  condition {
    path_pattern {
      values = ["/api/*"]
    }
  }
}
