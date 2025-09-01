output "secret_arn" {
  value = aws_secretsmanager_secret.dockerhub_credentials.arn
}
