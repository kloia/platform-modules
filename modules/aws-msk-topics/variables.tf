variable "cluster_name" {
  description = "Name of the MSK Provisioned cluster that holds the topics."
  type        = string
}

variable "topics" {
  description = <<-EOT
    Topics to manage, keyed by topic name. `configs` lists the topic-level Kafka settings that
    differ from `base_configs`. Values are strings, the way Kafka reports them.
  EOT
  type = map(object({
    partition_count    = number
    replication_factor = number
    configs            = optional(map(string), {})
  }))
  default = {}
}

variable "base_configs" {
  description = <<-EOT
    Topic configuration applied to every topic, under each topic's own `configs`.

    Leave it empty when the module only creates new topics.

    When adopting existing topics with `import`, set it to the broker's full per-topic
    configuration as DescribeTopic returns it, defaults included. On import the provider stores
    `configs` as that full configuration, so a `configs` that lists only some keys plans an
    in-place update that removes the others. With every key present here, an imported topic
    plans no change. Re-check the values after a Kafka version upgrade, because broker defaults
    can move and this map would pin the old ones.
  EOT
  type        = map(string)
  default     = {}
}
