# Offline plan fixture for the aws-msk-connect module.
#
# This is NOT a deployable stack. It exercises every resource type and the
# module validation blocks so the wiring can be verified with `terraform plan`
# without AWS credentials or a live cluster. The provider flags below skip
# credential/account discovery only so planning works offline.

provider "aws" {
  region                      = "eu-west-1"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

module "msk_connect" {
  source = "../.."

  custom_plugins = {
    couchbase = {
      name              = "couchbase-kafka-source-4.1.14-a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2"
      description       = "Couchbase Kafka source connector 4.1.14 + AWS config-provider bundle"
      content_type      = "ZIP"
      s3_bucket_arn     = "arn:aws:s3:::msk-connect-plugins"
      s3_file_key       = "couchbase-kafka-connect-4.1.14-aws-provider-a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2.zip"
      s3_object_version = "fC5V0Y7f3j0KxQ9a1BmD2NpL"
    }
  }

  worker_configurations = {
    couchbase = {
      name                    = "couchbase-source-worker"
      properties_file_content = "key.converter=org.apache.kafka.connect.storage.StringConverter\nvalue.converter=org.apache.kafka.connect.converters.ByteArrayConverter\nconfig.providers=ssm\nconfig.providers.ssm.class=com.amazonaws.kafka.config.providers.SsmParamStoreConfigProvider\nconfig.providers.ssm.param.region=eu-west-1\noffset.storage.replication.factor=3\nconfig.storage.replication.factor=3\nstatus.storage.replication.factor=3\n"
    }
  }

  # The module creates the MSK Connect service execution role and injects its
  # ARN into every connector, so the connectors entries below omit
  # service_execution_role_arn.
  execution_role = {
    create            = true
    name              = "msk-connect-couchbase-source-exec"
    description       = "MSK Connect service execution role for the Couchbase CDC source connector"
    connector_name    = "couchbase-source"
    cluster_arn       = "arn:aws:kafka:eu-west-1:123456789012:cluster/example-msk-cluster/300d0000-0000-0005-000f-00000000000b-1"
    target_topic_name = "example-bucket.example.collection"
    ssm_parameter_arns = [
      "arn:aws:ssm:eu-west-1:123456789012:parameter/msk-connect/couchbase/username",
      "arn:aws:ssm:eu-west-1:123456789012:parameter/msk-connect/couchbase/password",
    ]
    kms_key_arn       = "arn:aws:kms:eu-west-1:123456789012:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    plugin_bucket_arn = "arn:aws:s3:::msk-connect-plugins"
  }

  connectors = {
    couchbase_source = {
      name                     = "couchbase-source"
      kafkaconnect_version     = "3.7.x"
      plugin_key               = "couchbase"
      worker_configuration_key = "couchbase"

      connector_configuration = {
        "connector.class"          = "com.couchbase.connect.kafka.CouchbaseSourceConnector"
        "couchbase.source.handler" = "com.couchbase.connect.kafka.handler.source.RawJsonSourceHandler"
        "couchbase.bucket"         = "example-bucket"
        "couchbase.collections"    = "example.collection"
        "couchbase.topic"          = "example-bucket.example.collection"
        "couchbase.enable.tls"     = "true"
        "couchbase.seed.nodes"     = "cb.example.com"
        "couchbase.network"        = "external"
        "couchbase.username"       = "$${ssm::/msk-connect/couchbase/username}"
        "couchbase.password"       = "$${ssm::/msk-connect/couchbase/password}"
        "key.converter"            = "org.apache.kafka.connect.storage.StringConverter"
        "value.converter"          = "org.apache.kafka.connect.converters.ByteArrayConverter"
        "config.action.reload"     = "none"
        "tasks.max"                = "1"
      }

      capacity = {
        provisioned_capacity = {
          mcu_count    = 1
          worker_count = 1
        }
      }

      kafka_cluster = {
        bootstrap_servers = "b-1.cluster.abc123.kafka.eu-west-1.amazonaws.com:9098"
        vpc = {
          security_groups = ["sg-0123456789abcdef0"]
          subnets         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1", "subnet-0123456789abcdef2"]
        }
      }

      kafka_cluster_client_authentication = {
        authentication_type = "IAM"
      }

      kafka_cluster_encryption_in_transit = {
        encryption_type = "TLS"
      }

      log_delivery = {
        worker_log_delivery = {
          cloudwatch_logs = {
            enabled   = true
            log_group = "/aws/msk-connect/couchbase"
          }
        }
      }
    }
  }

  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

# A second connector that shares the first call's plugin and worker
# configuration by ARN, with a connector-scoped role, two target topics and a
# module-created log group.
module "msk_connect_shared" {
  source = "../.."

  execution_role = {
    create            = true
    name              = "msk-connect-example-source-exec"
    connector_name    = "example-source"
    cluster_arn       = "arn:aws:kafka:eu-west-1:123456789012:cluster/example-msk-cluster/300d0000-0000-0005-000f-00000000000b-1"
    policy_scope      = "connector"
    target_topic_name = "example-bucket.example.first"
    target_topic_names = [
      "example-bucket.example.first",
      "example-bucket.example.second",
    ]
    ssm_parameter_arns = [
      "arn:aws:ssm:eu-west-1:123456789012:parameter/msk-connect/example-source/username",
      "arn:aws:ssm:eu-west-1:123456789012:parameter/msk-connect/example-source/password",
    ]
    kms_key_arn       = "arn:aws:kms:eu-west-1:123456789012:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    plugin_bucket_arn = "arn:aws:s3:::msk-connect-plugins"
    plugin_object_key = "couchbase-kafka-connect-4.1.14-aws-provider-a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2.zip"
  }

  connectors = {
    example_source = {
      name                 = "example-source"
      kafkaconnect_version = "3.7.x"

      custom_plugin = {
        arn      = module.msk_connect.custom_plugins["couchbase"].arn
        revision = module.msk_connect.custom_plugins["couchbase"].latest_revision
      }
      worker_configuration = {
        arn      = module.msk_connect.worker_configurations["couchbase"].arn
        revision = module.msk_connect.worker_configurations["couchbase"].latest_revision
      }

      connector_configuration = {
        "connector.class"          = "com.couchbase.connect.kafka.CouchbaseSourceConnector"
        "couchbase.source.handler" = "com.couchbase.connect.kafka.handler.source.RawJsonSourceHandler"
        "couchbase.bucket"         = "example-bucket"
        "couchbase.collections"    = "example.first,example.second"
        "couchbase.topic"          = "example-bucket.example.first"
        "couchbase.enable.tls"     = "true"
        "couchbase.seed.nodes"     = "cb.example.com"
        "couchbase.username"       = "$${ssm::/msk-connect/example-source/username}"
        "couchbase.password"       = "$${ssm::/msk-connect/example-source/password}"
        "tasks.max"                = "1"
      }

      capacity = {
        provisioned_capacity = {
          mcu_count    = 1
          worker_count = 1
        }
      }

      kafka_cluster = {
        bootstrap_servers = "b-1.cluster.abc123.kafka.eu-west-1.amazonaws.com:9098"
        vpc = {
          security_groups = ["sg-0123456789abcdef0"]
          subnets         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1", "subnet-0123456789abcdef2"]
        }
      }

      kafka_cluster_client_authentication = {
        authentication_type = "IAM"
      }

      kafka_cluster_encryption_in_transit = {
        encryption_type = "TLS"
      }

      create_cloudwatch_log_group            = true
      cloudwatch_log_group_retention_in_days = 14

      log_delivery = {
        worker_log_delivery = {
          cloudwatch_logs = {
            enabled   = true
            log_group = "/aws/msk-connect/example-source"
          }
        }
      }
    }
  }

  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}
