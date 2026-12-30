# Minimal caller of the aws-msk-scram-users module. Cluster, key and user names are placeholders.

provider "aws" {
  region = "eu-west-1"
}

module "msk_scram_users" {
  source = "../.."

  cluster_name = "example-cluster"
  kms_key_arn  = "arn:aws:kms:eu-west-1:111122223333:key/00000000-0000-0000-0000-000000000000"

  usernames = ["orders-reader", "orders-writer"]

  tags = {
    Environment = "example"
  }
}

output "secret_arns" {
  description = "Secret ARN per username."
  value       = module.msk_scram_users.secret_arns
}
