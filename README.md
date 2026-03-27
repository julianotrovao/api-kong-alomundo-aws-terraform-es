Aqui está o `README.md` completo, estruturado para ser lido com facilidade por leitores de tela como o **NVDA**, utilizando cabeçalhos lógicos e descrições detalhadas.

como subir a api  kong alomundo e   forma manual:
Para subir tudo manualmente, siga esta sequência de comandos:
1. 
Subir o ambiente:
docker-compose up -d
• 
O NVDA lerá a criação das redes e o início dos 3 containers.
2. 
Verificar se a API está enviando traces:
docker-compose logs -f otel-collector
• 
Sempre que você acessar a API, este log deve "pular" com dados técnicos.
3. 
Testar o acesso via Gateway:
curl http://localhost:8000/alomundo
4. 
Verificar a saúde dos containers:
docker ps


---

# Projeto Alo Mundo - DevOps Lab (AWS ECS + Kong + OpenTelemetry)

Este repositório contém a infraestrutura e o código para uma API Python (Flask) de alta disponibilidade, rodando em **AWS ECS Fargate**, gerenciada pelo **Kong API Gateway** e monitorada via **OpenTelemetry**.

## 🏗️ Arquitetura do Sistema

### Diagrama de Fluxo (Texto para NVDA)
O fluxo da aplicação segue esta sequência:
1. **Usuário/Client**: Faz uma requisição `GET` para o endereço do Kong Gateway no path `/alomundo`.
2. **Kong API Gateway**: Atua como o ponto de entrada único. Ele valida a rota e encaminha a requisição para a rede interna da AWS.
3. **AWS ECS Fargate**: O serviço `alomundo-service` recebe a requisição. Ele roda duas réplicas (containers) da aplicação Python para garantir resiliência.
4. **Aplicação Python**: Processa a requisição e gera um "Trace" (rastro) de execução.
5. **OpenTelemetry (Otel)**: Tanto o Kong quanto a API Python enviam dados de telemetria para um Collector central que exporta os dados para ferramentas de monitoramento (como CloudWatch ou Jaeger).

---

## 🛠️ Componentes do Projeto

### 1. Aplicação Python (`/app`)
* **Framework:** Flask.
* **Endpoints:** * `/`: Retorna o JSON "Alo Mundo - DevOps Lab no ECS".
    * `/health`: Endpoint de verificação de integridade (Health Check) usado pelo ECS.
* **Observabilidade:** Integrada com SDK do OpenTelemetry para rastreamento de spans.

### 2. Pipeline CI/CD (GitHub Actions)
A pipeline está configurada em `.github/workflows/main.yml` e realiza:
* **Build:** Cria a imagem Docker da aplicação.
* **Testes:** Execução de testes unitários via `pytest`.
* **Push:** Autentica na conta AWS `017121235801` e envia a imagem para o ECR: `treinamento/devops-repo`.
* **Tagging:** As imagens são tagueadas com o `SHA` do commit e como `latest`.

### 3. Infraestrutura como Código (Terraform)
Localizada na pasta `/terraform`, define:
* **ECS Cluster:** `treinamento-devops-cluster`.
* **Fargate Task Definition:** Configuração de CPU (256) e Memória (512) para os containers.
* **Security Groups:** Regras de firewall permitindo tráfego na porta `5000` (API) e `8000/8001` (Kong).
* **Kong Configuration:** Usa o provedor Terraform do Kong para criar o `Service` e a `Route` automaticamente após o deploy da infraestrutura.

---

## 🚀 Como Executar

### Pré-requisitos
1. **AWS CLI** configurado com as credenciais da conta `017121235801`.
2. **Terraform** instalado (versão 1.5+).
3. **Secrets no GitHub**: `AWS_ACCESS_KEY_ID` e `AWS_SECRET_ACCESS_KEY`.

### Passo a Passo

1. **Deploy da Imagem:**
   Realize um `git push` para a branch `main`. Isso acionará o GitHub Actions que fará o upload da imagem para o seu ECR.

2. **Provisionamento da Infra:**
   ```bash
   cd terraform
   terraform init
   terraform apply -auto-approve
   ```

3. **Validação:**
   Acesse a URL do seu Load Balancer ou o IP público do Kong:
   `curl http://<KONG_IP>:8000/alomundo`

---

## 📊 Monitoramento e SRE
* **OpenTelemetry:** O plugin `opentelemetry` está habilitado no Kong via Terraform.
* **Logs:** Os logs dos containers são enviados para o **AWS CloudWatch Logs**.
* **Escalabilidade:** O serviço ECS está configurado para manter sempre 2 réplicas ativas.

---

###ajustes finais e Observabilidade
Com todas as correções aplicadas, o ciclo de vida de uma requisição agora é:
1. 
Entrada: Usuário bate no IP Público do Kong (Porta 8000).
2. 
Roteamento: O Kong consulta o Route53, resolve o nome alomundo-api.devops.local e envia para a API (Porta 5000).
3. 
Processamento: A API Python gera a resposta "Alo Mundo".
4. 
Telemetria (API): A API envia o rastro (trace) para monitoramento-opentelemetry.devops.local:4317.
5. 
Telemetria (Kong): O Kong envia seu rastro para monitoramento-opentelemetry.devops.local:4318.
6. 
Saída: O Coletor centralizado recebe de ambos e cospe no CloudWatch Logs.
 
🏁 Próximo Passo
Sua infraestrutura está 100% mapeada e corrigida com as melhores práticas de multicloud e SRE.
3. Descrição da Topologia para o Leitor de Tela
A estrutura da sua rede agora funciona assim:
• 
VPC 10.0.0.0/16: O cercado principal de toda a sua infraestrutura.
• 
Subnets 10.0.1.0/24 e 10.0.2.0/24: Duas áreas em zonas de disponibilidade diferentes (1a e 1b) para garantir que, se um datacenter da AWS falhar, o outro segura a onda.
• 
Internet Gateway: A "porta da rua" que permite que o Kong receba requisições externas e que os containers baixem atualizações.
• 
DNS devops.local: Um servidor de nomes interno. Quando o Kong tentar acessar alomundo-api.devops.local, a AWS resolverá isso para o IP privado de um dos seus containers Python dentro dessas subnets.
 1. 
Rede: VPC, Subnets e DNS Privado.
2. 
Segurança: OIDC, IAM Roles e Security Groups (self-reference).
3. 
App: Flask com OpenTelemetry.
4. 
Gateway: Kong Gateway (DB-less).
5. 
CI/CD: GitHub Actions com Build de Imagem e Deploy de Infra.
6. 
Estado: Persistência via S3.
Como você está adicionando o backend agora, o Terraform precisará migrar os dados do seu computador para a nuvem. No seu terminal, execute:
1. 
Crie o bucket via CLI (se ainda não existir):
aws s3 mb s3://backend-states-alomundo-api --region us-east-1
2. 
Inicialize a migração:
terraform init
• 
O Terraform perguntará se você deseja copiar o estado existente para o novo backend. Digite yes.
 