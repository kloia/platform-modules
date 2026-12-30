resource "random_password" "this" {
  for_each = var.usernames

  length  = 32
  special = false
}

resource "aws_secretsmanager_secret" "this" {
  for_each = var.usernames

  # MSK only accepts secrets whose name starts with AmazonMSK_.
  name        = "AmazonMSK_${var.cluster_name}-secret-${each.key}"
  description = "SCRAM user ${each.key} on ${var.cluster_name}"
  kms_key_id  = var.kms_key_arn

  tags = merge(var.tags, { Name = each.key })
}

resource "aws_secretsmanager_secret_version" "this" {
  for_each = var.usernames

  secret_id = aws_secretsmanager_secret.this[each.key].id
  secret_string = jsonencode({
    username = each.key
    password = random_password.this[each.key].result
  })
}

data "aws_iam_policy_document" "this" {
  for_each = var.usernames

  statement {
    sid       = "AWSKafkaResourcePolicy"
    effect    = "Allow"
    actions   = ["secretsmanager:getSecretValue"]
    resources = [aws_secretsmanager_secret.this[each.key].arn]

    principals {
      type        = "Service"
      identifiers = ["kafka.amazonaws.com"]
    }
  }
}

resource "aws_secretsmanager_secret_policy" "this" {
  for_each = var.usernames

  secret_arn = aws_secretsmanager_secret.this[each.key].arn
  policy     = data.aws_iam_policy_document.this[each.key].json
}
