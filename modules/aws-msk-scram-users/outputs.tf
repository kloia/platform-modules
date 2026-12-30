output "secret_arns" {
  description = "Secret ARN per username, for extra_scram_secret_arns of aws-msk-apache-kafka-cluster-master."
  # Wait for the value and policy: MSK reads the secret when it is associated.
  value      = { for username, secret in aws_secretsmanager_secret.this : username => secret.arn }
  depends_on = [aws_secretsmanager_secret_version.this, aws_secretsmanager_secret_policy.this]
}
