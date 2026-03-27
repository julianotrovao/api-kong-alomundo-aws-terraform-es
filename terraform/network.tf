# 1. Criação da VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "vpc-infra-devops"
  }
}

# 2. Internet Gateway (Para permitir saída/entrada de dados)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "igw-infra-devops"
  }
}

# 3. Subnets Públicas (Ex: para Load Balancers)
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "subnet-public-1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "subnet-public-2"
  }
}

# 4. Tabela de Roteamento para as Subnets Públicas
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "rt-public"
  }
}

resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
  # 5. Namespace de DNS Privado (Cloud Map)
resource "aws_service_discovery_private_dns_namespace" "devops_local" {
  name        = "devops.local"
  description = "DNS interno para comunicacao entre Kong e API"
  vpc         = aws_vpc.main.id # Referenciando sua VPC criada acima
}

# 6. Registro para a API Python
resource "aws_service_discovery_service" "alomundo_discovery" {
  name = "alomundo-api"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.devops_local.id
    dns_records {
      ttl  = 60
      type = "A"
    }
    routing_policy = "MULTIVALUE"
  }

  health_check_custom_config {
    failure_threshold = 1
  }
}
}