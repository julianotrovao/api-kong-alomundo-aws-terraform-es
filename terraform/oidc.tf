# 1. Provedor de Identidade OIDC para o GitHub
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  # Thumbprint oficial do GitHub
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

# 2. Role que o GitHub Actions irá assumir
resource "aws_iam_role" "github_oidc_role" {
  name = "github-actions-oidc-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRoleWithWebIdentity"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github.arn
        }
        Condition = {
          StringLike = {
            # IMPORTANTE: Altere 'seu-usuario' pelo seu nome no GitHub
            "token.actions.githubusercontent.com:sub": "repo:seu-usuario/*:*"
          }
        }
      }
    ]
  })
}

# 3. Anexar permissões à Role (Exemplo: Admin para o Lab)
resource "aws_iam_role_policy_attachment" "oidc_admin_attach" {
  role       = aws_iam_role.github_oidc_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# Output para copiar para o GitHub
output "github_actions_role_arn" {
  value       = aws_iam_role.github_oidc_role.arn
  description = "Copie este ARN para a secret do GitHub"
}