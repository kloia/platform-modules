# Complete example

Creates two topics on a cluster named `example-cluster`. The names are placeholders; point
`cluster_name` at a real MSK Provisioned cluster before planning.

```bash
terraform init
terraform plan
```

`main.tf` carries a commented `import` block that shows how to adopt a topic that already
exists. Set `base_configs` to the topic's full live configuration before importing; the module
README explains why.
