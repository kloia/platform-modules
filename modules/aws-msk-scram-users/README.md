# aws-msk-scram-users

Creates SASL/SCRAM users for one Amazon MSK cluster. Each entry in `usernames` gets:

- a random 32-character password
- a Secrets Manager secret named `AmazonMSK_<cluster_name>-secret-<username>`, encrypted with your
  KMS key, that holds `{"username": ..., "password": ...}`
- a resource policy that lets `kafka.amazonaws.com` read the secret

The module does not attach the users to the cluster.
[`aws_msk_scram_secret_association`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/msk_scram_secret_association)
is authoritative for the whole cluster: a second association would remove the secrets it does not
list. Pass the ARNs to the module that owns the association instead.

## Usage

With `aws-msk-apache-kafka-cluster-master` v0.3.0 or later:

```hcl
module "msk_scram_users" {
  source = "git::https://github.com/kloia/platform-modules.git?ref=module/aws-msk-scram-users/v0.1.0"

  cluster_name = "example-cluster"
  kms_key_arn  = "arn:aws:kms:eu-west-1:111122223333:key/00000000-0000-0000-0000-000000000000"
  usernames    = ["orders-reader", "orders-writer"]
}

module "msk_cluster" {
  source = "git::https://github.com/kloia/platform-modules.git?ref=module/aws-msk-apache-kafka-cluster-master/v0.4.0"

  name                      = "example-cluster"
  client_sasl_scram_enabled = true
  extra_scram_secret_arns   = values(module.msk_scram_users.secret_arns)

  # ... the other cluster inputs
}
```

`examples/complete` has a runnable caller of this module alone.

## Before you use it

- **Passwords are stored in the Terraform state in plain text.** Encrypt the state backend and
  restrict who can read it.
- **MSK rejects secrets encrypted with the default Secrets Manager key** (`aws/secretsmanager`).
  `kms_key_arn` must be a customer-managed key.
- **Removing a username schedules its secret for deletion in 30 days.** Secrets Manager keeps the
  name reserved during that time, so the same username cannot be created again on that cluster
  until the window ends.
- **New users can use every topic while `allow.everyone.if.no.acl.found` is `true`**, which is the
  MSK default. Kafka then allows any authenticated user on a resource that has no ACL. This module
  creates no ACLs.

## Requirements

| Name | Version |
|---|---|
| terraform | `>= 1.5.2` |
| aws | `>= 5.0, < 7.0.0` |
| random | `>= 3.5, < 4.0.0` |

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `cluster_name` | MSK cluster the users belong to. Part of each secret's name | `string` | n/a | yes |
| `kms_key_arn` | Customer-managed KMS key for the secrets | `string` | n/a | yes |
| `usernames` | SCRAM usernames to create, one secret each | `set(string)` | n/a | yes |
| `tags` | Tags for the secrets | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `secret_arns` | Secret ARN per username, for `extra_scram_secret_arns` of `aws-msk-apache-kafka-cluster-master` |

## Notes

- **No provider block** is declared; the caller's AWS provider configuration is inherited.
- Each secret's `Name` tag is the username and overrides a `Name` in `tags`.
