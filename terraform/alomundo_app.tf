# --- SECURITY GROUP PARA A API ---
resource "aws_security_group" "alomundo_sg" {
  name   = "alomundo-api-sg"
  vpc_id = data.aws_vpc.default.id
  # Permitir tráfego vindo apenas do Kong (que configuraremos depois)
  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Em produção, restrinja ao SG do Kong
  }
  egress { from_port = 0; to_port = 0; protocol = "-1"; cidr_blocks = ["0.0.0.0/0"] }
}

# --- TASK DEFINITION ---
resource "aws_ecs_task_definition" "alomundo" {
  family                   = "alomundo-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([{
    name      = "alomundo-api"
    image     = "017121235801.dkr.ecr.us-east-1.amazonaws.com/treinamento/devops-repo:latest"
    essential = true
    portMappings = [{
      containerPort = 5000
      hostPort      = 5000
    }]
    # Configuração OpenTelemetry Collector (Sidecar simplificado)
    # Em produção, você adicionaria outro container aqui para o Collector
  }])
}

# --- ECS SERVICE ---
resource "aws_ecs_service" "alomundo" {
  name            = "alomundo-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.alomundo.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = data.aws_subnets.public.ids
    security_groups  = [aws_security_group.alomundo_sg.id]
    assign_public_ip = true # Necessário se não houver NAT Gateway
  }
}