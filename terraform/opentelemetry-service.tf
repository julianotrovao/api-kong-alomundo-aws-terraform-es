# Registro para o Coletor de Monitoramento
resource "aws_service_discovery_service" "otel_discovery" {
  name = "monitoramento-opentelemetry" # Isso gera o prefixo do DNS

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.devops_local.id
    dns_records {
      ttl  = 60
      type = "A"
    }
  }

  health_check_custom_config {
    failure_threshold = 1
  }
}