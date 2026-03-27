# --- SECURITY GROUP PARA O KONG ---
resource "aws_security_group" "kong_sg" {
  name   = "kong-gateway-sg"
  vpc_id = data.aws_vpc.default.id

  # Porta de Proxy (Tráfego dos usuários)
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Porta Admin (Restringir apenas ao seu IP ou VPN em produção)
  ingress {
    from_port   = 8001
    to_port     = 8001
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  egress { from_port = 0; to_port = 0; protocol = "-1"; cidr_blocks = ["0.0.0.0/0"] }
}

# --- TASK DEFINITION DO KONG (MODO DB-LESS) ---
resource "aws_ecs_task_definition" "kong" {
  family                   = "kong-gateway"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([{
    name  = "kong-gateway"
    image = "kong:latest"
    essential = true
    environment = [
      { name = "KONG_DATABASE", value = "off" }, # Modo DB-less para facilitar o Lab
      { name = "KONG_PROXY_LISTEN", value = "0.0.0.0:8000" },
      { name = "KONG_ADMIN_LISTEN", value = "0.0.0.0:8001" },
      { name = "KONG_PROXY_ACCESS_LOG", value = "/dev/stdout" },
      { name = "KONG_PROXY_ERROR_LOG", value = "/dev/stderr" }
    ]
    portMappings = [
      { containerPort = 8000, hostPort = 8000 },
      { containerPort = 8001, hostPort = 8001 }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/kong-gateway"
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = "kong"
      }
    }
  }])
}

# --- SERVIÇO ECS PARA O KONG ---
resource "aws_ecs_service" "kong" {
  name            = "kong-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.kong.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = data.aws_subnets.public.ids
    security_groups  = [aws_security_group.kong_sg.id]
    assign_public_ip = true
  }
}