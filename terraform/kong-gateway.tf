resource "aws_ecs_task_definition" "kong" {
  family                   = "kong-gateway"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([{
    name      = "kong-gateway"
    image     = "kong:latest"
    essential = true
    
    environment = [
      { name = "KONG_DATABASE", value = "off" },
      { name = "KONG_PROXY_LISTEN", value = "0.0.0.0:8000" },
      { name = "KONG_ADMIN_LISTEN", value = "0.0.0.0:8001" },
      { name = "KONG_PROXY_ACCESS_LOG", value = "/dev/stdout" },
      { name = "KONG_PROXY_ERROR_LOG", value = "/dev/stderr" },
      { name = "KONG_DECLARATIVE_CONFIG", value = "/etc/kong/kong.yml" }
    ]

    portMappings = [
      { containerPort = 8000, hostPort = 8000 },
      { name = "admin", containerPort = 8001, hostPort = 8001 }
    ]

    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/kong-gateway"
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = "kong"
        "awslogs-create-group"  = "true"
      }
    }
  }])
}