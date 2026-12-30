# aws-msk-topics

Manages Kafka topics on one Amazon MSK Provisioned cluster with the AWS provider's
[`aws_msk_topic`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/msk_topic)
resource. The cluster is looked up by name, and each entry in `topics` becomes one topic.

The resource uses the [MSK topic API](https://docs.aws.amazon.com/msk/latest/developerguide/msk-topic-operations-information.html)
on the MSK control plane. Terraform needs no network path to the brokers, no VPN and no Kafka
client, so a CI runner outside the cluster's VPC can plan and apply it.

The topic API requires a Provisioned cluster (not Serverless) running Apache Kafka 3.6.0 or
later, in the `ACTIVE` state. Its responses can lag changes by about a minute.

## Usage

```hcl
module "msk_topics" {
  source = "git::https://github.com/kloia/platform-modules.git?ref=module/aws-msk-topics/v0.1.0"

  cluster_name = "example-cluster"

  topics = {
    "orders.created.v1" = {
      partition_count    = 6
      replication_factor = 3
      configs = {
        "retention.ms" = "259200000"
      }
    }
  }
}
```

`examples/complete` has a runnable caller with a commented import block.

## What changes do

| Change | Effect |
|---|---|
| `partition_count` raised | Updated in place. Kafka cannot reduce the partition count. |
| `configs` or `base_configs` changed | Updated in place. |
| `replication_factor`, the topic name or the cluster changed | Forces replacement: the topic is deleted with every message in it, then created again. |
| Topic removed from `topics` | Destroy. |

Every topic carries `lifecycle { prevent_destroy = true }`, so a plan that would replace or
destroy a topic fails instead. Deleting a topic is a deliberate change to the module, not a map
edit. To change the replication factor of a live topic, reassign partitions on the broker side;
this module cannot do it without data loss.

## Adopting existing topics

Import ID format: `<cluster_arn>,<topic_name>`.

```hcl
import {
  to = module.msk_topics.aws_msk_topic.this["orders.created.v1"]
  id = "arn:aws:kafka:eu-west-1:111122223333:cluster/example-cluster/00000000-0000-0000-0000-000000000000-1,orders.created.v1"
}
```

Terraform 1.7 and later can drive one import block with `for_each`. Below 1.7, write one literal
import block per topic.

**Set `base_configs` before importing.** On import the provider sets `configs` to the topic's
full configuration as DescribeTopic returns it, every broker default included. If the module's
`configs` lists only some keys, the plan shows an in-place update that removes the rest. Pass the
broker's full per-topic configuration in `base_configs` and keep only per-topic differences in
each topic's `configs`; the imported topics then plan no change. Read the live values with
`aws kafka describe-topic` on one topic. After a Kafka version upgrade, compare again: a moved
broker default shows up as a planned change, and applying it would pin the old value on every
topic.

Callers that only create new topics can leave `base_configs` empty.

## IAM permissions

`kafka-cluster:Connect` is granted on the cluster ARN. Every other `kafka-cluster:*` action is
granted on the topic ARN
(`arn:aws:kafka:<region>:<account>:topic/<cluster-name>/<cluster-uuid>/<topic-name>`, a `*` suffix
covers all topics).

| Step | Actions |
|---|---|
| Cluster lookup (plan and apply) | `kafka:ListClusters`, `kafka:GetBootstrapBrokers` |
| Plan, refresh, import | `kafka-cluster:Connect`, `kafka-cluster:DescribeTopic`, `kafka-cluster:DescribeTopicDynamicConfiguration` |
| Apply: create | add `kafka-cluster:CreateTopic` |
| Apply: update | add `kafka-cluster:AlterTopic`, `kafka-cluster:AlterTopicDynamicConfiguration` |
| Apply: delete | add `kafka-cluster:DeleteTopic` |

Source: [IAM permissions for topic operations APIs](https://docs.aws.amazon.com/msk/latest/developerguide/msk-topic-operations-information.html).

## Requirements

| Name | Version |
|---|---|
| terraform | `>= 1.5.2` |
| aws | `>= 6.38.0, < 7.0.0` (`aws_msk_topic` was added in 6.38.0) |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `cluster_name` | Name of the MSK Provisioned cluster that holds the topics | `string` | n/a | yes |
| `topics` | Topics keyed by name, each with `partition_count`, `replication_factor` and optional `configs` | `map(object)` | `{}` | no |
| `base_configs` | Topic configuration merged under every topic's `configs`; see [Adopting existing topics](#adopting-existing-topics) | `map(string)` | `{}` | no |

### `topics` object

| Key | Description | Type | Required |
|---|---|---|---|
| `partition_count` | Number of partitions. Can only grow. | `number` | yes |
| `replication_factor` | Replicas per partition. Changing it forces replacement. | `number` | yes |
| `configs` | Topic-level Kafka settings that override `base_configs`, as strings | `map(string)` | no (default `{}`) |

## Outputs

| Name | Description |
|---|---|
| `cluster_arn` | ARN of the MSK cluster that holds the topics |
| `topic_arns` | Topic ARNs, keyed by topic name |

## Notes

- **No provider block** is declared; the caller's AWS provider configuration is inherited.
- `configs` is sent as one JSON object built from `merge(base_configs, configs)`, so a topic's own
  key always wins.
