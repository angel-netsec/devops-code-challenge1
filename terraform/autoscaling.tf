# Auto Scaling for Frontend Service
# Registers the frontend ECS service so Application Auto Scaling can adjust its running task count.
resource "aws_appautoscaling_target" "frontend" {
  max_capacity       = var.max_tasks # Maximum number of frontend Fargate tasks allowed during high traffic
  min_capacity       = var.min_tasks # Minimum number of frontend Fargate tasks kept running at all times
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.frontend.name}"
  scalable_dimension = "ecs:service:DesiredCount" # Tells AWS to scale the ECS service's desired task count
  service_namespace  = "ecs"
}

# Automatically adds or removes frontend tasks to keep average CPU usage near var.cpu_threshold
resource "aws_appautoscaling_policy" "frontend_cpu" {
  name               = "${var.project_name}-frontend-cpu-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.frontend.resource_id
  scalable_dimension = aws_appautoscaling_target.frontend.scalable_dimension
  service_namespace  = aws_appautoscaling_target.frontend.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization" # Tracks average CPU % across frontend tasks
    }
    target_value = var.cpu_threshold # Target CPU percentage threshold (e.g., 70 or 80)
  }
}

# Auto Scaling for Backend Service
# Registers the backend ECS service so Application Auto Scaling can adjust its running task count.
resource "aws_appautoscaling_target" "backend" {
  max_capacity       = var.max_tasks
  min_capacity       = var.min_tasks
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.backend.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

# Automatically adds or removes backend tasks to keep average CPU usage near var.cpu_threshold
resource "aws_appautoscaling_policy" "backend_cpu" {
  name               = "${var.project_name}-backend-cpu-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.backend.resource_id
  scalable_dimension = aws_appautoscaling_target.backend.scalable_dimension
  service_namespace  = aws_appautoscaling_target.backend.service_namespace

  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    target_value = var.cpu_threshold
  }
}
