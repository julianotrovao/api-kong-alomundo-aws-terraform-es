resource "aws_ecs_task_definition" "alomundo" {
  family                   = "alomundo-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([{
    name      = "alomundo-api"
    image     = "017121235801.dkr.ecr.us-east-1.amazonaws.com/treinamento/devops-repo:latest"
    essential = true
    
    portMappings = [{
      containerPort = 5000
      hostPort      = 5000
      protocol      = "tcp"
    }]

    # Configuração de Logs para auditoria SRE
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/alomundo-api"
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = "ecs"
        "awslogs-create-group"  = "true"
      }
    }

    # Variáveis de ambiente para OpenTelemetry (Otel)
	environment = [
  { name = "OTEL_EXPORTER_OTLP_ENDPOINT", value = "http://monitoramento-opentelemetry.devops.local:4317" },
  { name = "OTEL_SERVICE_NAME", value = "alomundo-api" }
]
  }])
}