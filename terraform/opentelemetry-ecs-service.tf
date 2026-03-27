resource "aws_ecs_service" "otel_collector" {
  name            = "otel-collector-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.otel_task.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.public_1.id, aws_subnet.public_2.id]
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = true
  }

  service_registries {
    registry_arn = aws_service_discovery_service.otel_discovery.arn
  }
}