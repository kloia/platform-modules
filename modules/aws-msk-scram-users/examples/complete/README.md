# Complete example

Creates two SCRAM users for a cluster named `example-cluster`. The names and the KMS key ARN are
placeholders; replace them with real values before planning.

```bash
terraform init
terraform plan
```

The users cannot log in until their secrets are associated with the cluster. Pass `secret_arns`
to the cluster module; the module README shows how.
