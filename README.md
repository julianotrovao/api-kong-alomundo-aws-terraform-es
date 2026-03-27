# api-kong-alomundo-aws-terraform-es
Vamos fazer uma mudança estrutural importante: vamos migrar o orquestrador de Docker Swarm para AWS ECS (Fargate), que é o padrão da AWS. Isso altera o arquivo de composição (que não será mais usado) para Definições de Tarefa (Task Definitions) e Serviços do ECS.
