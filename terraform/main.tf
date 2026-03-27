terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    # Provedor para configurar o Kong Gateway
    kong = {
      source  = "kong/kong"
      version = "6.0.0" 
    }
  }

  # --- CONFIGURAÇÃO DO BACKEND PARA ESTADO REMOTO ---
  # Este bloco impede que o arquivo .tfstate fique apenas na sua máquina
  backend "s3" {
    bucket  = "backend-states-alomundo-api"
    key     = "devops-lab/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
    # Recomendado: Crie uma tabela DynamoDB 'terraform-lock' para evitar conflitos
    # dynamodb_table = "terraform-lock"
  }
}

provider "aws" {
  region = "us-east-1"
}

# --- CONFIGURAÇÃO DO PROVIDER KONG ---
provider "kong" {
  # Endpoint da Admin API do Kong (Porta 8001)
  kong_admin_uri = "http://kong-admin.devops.local:8001" 
}

# --- ECS CLUSTER ---
resource "aws_ecs_cluster" "main" {
  name = "treinamento-devops-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled" # Ativa métricas detalhadas no CloudWatch
  }
}

# --- IAM ROLES ---
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecs_task_execution_role_devops"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy_attachment" "cloudwatch_logs" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}