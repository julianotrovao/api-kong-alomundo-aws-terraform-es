# 1. Configuração do Service no Kong
# Aqui o Kong registra a existência da sua API Python.
resource "kong_service" "alomundo_service" {
  name     = "alomundo-backend"
  protocol = "http"
  
  # CORREÇÃO: Usando o DNS interno criado no Cloud Map
  host     = "alomundo-api.devops.local" 
  port     = 5000
}

# 2. Configuração da Rota no Kong
# Define como o mundo externo chega até o serviço acima.
resource "kong_route" "alomundo_route" {
  name            = "alomundo-route"
  protocols       = ["http", "https"]
  paths           = ["/alomundo"]
  service_id      = kong_service.alomundo_service.id
  strip_path      = true
}

# 3. Configuração do Plugin OpenTelemetry no Kong
# Faz o Gateway enviar os dados de performance para o coletor central.
resource "kong_plugin" "opentelemetry" {
  name       = "opentelemetry"
  service_id = kong_service.alomundo_service.id
  
  config_json = jsonencode({
    # CORREÇÃO: Endpoint apontando para o DNS do Coletor Centralizado
    # Usamos a porta 4318 (HTTP) que liberamos no Security Group.
    endpoint = "http://monitoramento-opentelemetry.devops.local:4318/v1/traces"
    
    # Adicionando o nome do serviço para aparecer corretamente no monitoramento
    resource_attributes = {
      "service.name" = "kong-gateway"
    }
  })
}