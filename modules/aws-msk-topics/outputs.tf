output "cluster_arn" {
  description = "ARN of the MSK cluster that holds the topics."
  value       = data.aws_msk_cluster.this.arn
}

output "topic_arns" {
  description = "Topic ARNs, keyed by topic name."
  value       = { for name, topic in aws_msk_topic.this : name => topic.arn }
}
