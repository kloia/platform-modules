# Manages Kafka topics on one Amazon MSK Provisioned cluster through the MSK topic API
# (CreateTopic, DescribeTopic, UpdateTopic, DeleteTopic). Terraform talks to the MSK control
# plane only, so the runner needs no network path to the brokers and no Kafka client.
#
# Changing `name` or `replication_factor`, or pointing at another cluster, replaces the topic.
# A replacement deletes the topic with all of its messages, so prevent_destroy turns such a
# plan into an error. Removing a key from var.topics fails the same way. `partition_count`
# changes in place and Kafka only lets it grow.

data "aws_msk_cluster" "this" {
  cluster_name = var.cluster_name
}

resource "aws_msk_topic" "this" {
  for_each = var.topics

  cluster_arn        = data.aws_msk_cluster.this.arn
  name               = each.key
  partition_count    = each.value.partition_count
  replication_factor = each.value.replication_factor

  # Topic-level keys win over base_configs. See base_configs in variables.tf before adopting
  # existing topics.
  configs = jsonencode(merge(var.base_configs, each.value.configs))

  lifecycle {
    prevent_destroy = true
  }
}
