import os
from flask import Flask, jsonify
from opentelemetry import trace
from opentelemetry.sdk.resources import Resource
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter

# --- 1. CONFIGURAÇÃO DO OPENTELEMETRY (OTEL) ---
# Definimos o nome do serviço que aparecerá no CloudWatch/AWS X-Ray
resource = Resource.create({"service.name": "alomundo-api-devops"})
provider = TracerProvider(resource=resource)

# Configuramos o Exporter para enviar dados ao nosso Coletor Central via gRPC
# O endpoint virá da variável de ambiente que definimos na Task Definition
otlp_exporter = OTLPSpanExporter(
    endpoint=os.getenv("OTEL_EXPORTER_OTLP_ENDPOINT", "http://monitoramento-opentelemetry.devops.local:4317"),
    insecure=True
)

processor = BatchSpanProcessor(otlp_exporter)
provider.add_span_processor(processor)
trace.set_tracer_provider(provider)
tracer = trace.get_tracer(__name__)

# --- 2. INICIALIZAÇÃO DA APLICAÇÃO FLASK ---
app = Flask(__name__)

# Rota de Health Check (Essencial para o ECS Fargate saber que o container está ok)
@app.route('/health')
def health():
    return jsonify({"status": "healthy", "container": "python-flask"}), 200

# Rota Principal (Onde a mágica acontece)
@app.route('/')
@app.route('/alomundo')
def hello():
    # Criamos um 'Span' (rastreio) para monitorar esta requisição específica
    with tracer.start_as_current_span("process-request"):
        return jsonify({
            "message": "Alo Mundo - DevOps Lab na AWS!",
            "stack": "Python/Flask + Kong Gateway + ECS Fargate",
            "monitoring": "OpenTelemetry Centralizado",
            "aws_account": "017121235801"
        }), 200

if __name__ == '__main__':
    # Rodando na porta 5000, que liberamos no Security Group 'self'
    app.run(host='0.0.0.0', port=5000)