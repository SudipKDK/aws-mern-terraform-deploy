resource "aws_secretsmanager_secret" "app" {
  name                    = "blog/app-secrets"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id = aws_secretsmanager_secret.app.id
  secret_string = jsonencode({
    MONGO_URI  = var.mongo_uri
    JWT_SECRET = var.jwt_secret
  })
}
