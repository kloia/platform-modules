# Minimal caller of the aws-msk-topics module. Cluster and topic names are placeholders.

provider "aws" {
  region = "eu-west-1"
}

module "msk_topics" {
  source = "../.."

  cluster_name = "example-cluster"

  topics = {
    "orders.created.v1" = {
      partition_count    = 6
      replication_factor = 3
      configs = {
        "retention.ms" = "259200000"
      }
    }

    "orders.cancelled.v1" = {
      partition_count    = 3
      replication_factor = 3
    }
  }
}

# Adopting a topic that already exists on the cluster: uncomment, set the real cluster ARN,
# and set base_configs to the topic's full live configuration first (see the module README).
# The ID is "<cluster_arn>,<topic_name>". Below Terraform 1.7, write one block like this per
# topic; for_each in import blocks needs 1.7 or later.
#
# import {
#   to = module.msk_topics.aws_msk_topic.this["orders.created.v1"]
#   id = "arn:aws:kafka:eu-west-1:111122223333:cluster/example-cluster/00000000-0000-0000-0000-000000000000-1,orders.created.v1"
# }

output "topic_arns" {
  description = "Topic ARNs, keyed by topic name."
  value       = module.msk_topics.topic_arns
}
