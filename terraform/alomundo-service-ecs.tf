resource "aws_ecs_service" "alomundo" {
  name            = "alomundo-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.alomundo.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = [aws_subnet.public_1.id, aws_subnet.public_2.id]
    security_groups  = [aws_security_group.ecs_sg.id]
    assign_public_ip = true
  }

  # Integração com o Cloud Map (Service Discovery)
  service_registries {
    registry_arn = aws_service_discovery_service.alomundo_discovery.arn
  }

  depends_on = [aws_service_discovery_service.alomundo_discovery]
}