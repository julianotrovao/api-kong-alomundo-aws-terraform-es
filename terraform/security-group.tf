resource "aws_security_group" "ecs_sg" {
  name        = "ecs-tasks-sg"
  description = "Acesso para Kong, API Python e Coletor OpenTelemetry"
  vpc_id      = aws_vpc.main.id

  # --- 1. REGRAS PARA O KONG GATEWAY (PÚBLICO) ---

  # Porta 8000: Entrada de tráfego dos usuários finais.
  ingress {
    protocol    = "tcp"
    from_port   = 8000
    to_port     = 8000
    cidr_blocks = ["0.0.0.0/0"]
    description = "Acesso publico ao Proxy do Kong"
  }

  # Porta 8001: Interface de Admin para o Terraform configurar rotas.
  ingress {
    protocol    = "tcp"
    from_port   = 8001
    to_port     = 8001
    cidr_blocks = ["0.0.0.0/0"] 
    description = "Acesso a API de Admin do Kong (Gerenciamento)"
  }

  # --- 2. REGRAS INTERNAS (COMUNICAÇÃO ENTRE TASKS) ---

  # Porta 5000: Comunicação do Kong para a API Python.
  # O 'self = true' permite que o tráfego flua entre containers no mesmo SG.
  ingress {
    protocol    = "tcp"
    from_port   = 5000
    to_port     = 5000
    self        = true 
    description = "Kong encaminhando trafego para a API Python"
  }

  # Porta 4317: OpenTelemetry Protocol (OTLP) via gRPC.
  # Usada pela API e Kong para enviar traces ao Coletor Central.
  ingress {
    protocol    = "tcp"
    from_port   = 4317
    to_port     = 4317
    self        = true
    description = "Envio de traces via gRPC para o OTel Collector"
  }

  # Porta 4318: OpenTelemetry Protocol (OTLP) via HTTP.
  # Alternativa de transporte de métricas/traces.
  ingress {
    protocol    = "tcp"
    from_port   = 4318
    to_port     = 4318
    self        = true
    description = "Envio de traces via HTTP para o OTel Collector"
  }

  # --- 3. SAÍDA (EGRESS) ---
  # Necessário para baixar imagens do ECR e enviar dados para o CloudWatch.
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
    description = "Permitir saida total para internet e servicos AWS"
  }

  tags = {
    Name = "sg-devops-lab-completo"
    Environment = "Treinamento"
  }
}