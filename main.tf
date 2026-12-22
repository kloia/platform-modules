// Karpenter infra resources and IRSA

locals {
  environment = var.environment
  # Defaults to "<environment>-eks" so existing callers plan no change.
  cluster_name = coalesce(var.cluster_name, "${local.environment}-eks")
}

module "karpenter" {

  source = "git::https://github.com/terraform-aws-modules/terraform-aws-eks.git//modules/karpenter?ref=v20.31.0"

  cluster_name = local.cluster_name

  create = var.deploy_karpenter

  # Pod Identity
  create_pod_identity_association = true
  namespace                       = var.karpenter_namespace
  service_account                 = var.karpenter_service_account

  create_iam_role      = true
  create_node_iam_role = true

  enable_v1_permissions = var.enable_karpenter_v1_permissions

  # Extra controller permissions; newer Karpenter releases need some the v20 policy lacks
  iam_policy_statements = var.karpenter_controller_iam_policy_statements

  node_iam_role_additional_policies = var.node_iam_role_additional_policies
  node_iam_role_attach_cni_policy   = var.node_iam_role_attach_cni_policy

}

# resource "aws_iam_service_linked_role" "karpenter" {
#   aws_service_name = "spot.amazonaws.com"
# }
