variable "deploy_karpenter" {
  default = true
  type    = bool
}

variable "karpenter_namespace" {
  description = "Karpenter Namespace"
  type        = string
  default     = "karpenter"
}

variable "karpenter_service_account" {
  description = "Karpenter Service Account Name"
  type        = string
  default     = "karpenter"
}

variable "node_iam_role_arn" {
  description = "EKS Managed Node Group Role ARN"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name. Leave null for \"<environment>-eks\"; set it when the cluster is named otherwise, such as a second cluster in another region."
  type        = string
  default     = null
}

variable "enable_karpenter_v1_permissions" {
  description = "Enable Karpenter v1 permissions"
  type        = bool
  default     = false

}

variable "karpenter_controller_iam_policy_statements" {
  description = "Extra IAM policy statements for the Karpenter controller role, e.g. iam:ListInstanceProfiles for Karpenter 1.7+"
  type        = any
  default     = []
}

variable "node_iam_role_additional_policies" {
  description = "Additional IAM policies to attach to the Karpenter node IAM role, as a map of name to policy ARN. Defaults to AmazonEBSCSIDriverPolicy for backward compatibility; set to {} once the EBS CSI driver has its own IRSA or Pod Identity role."
  type        = map(string)
  default = {
    AmazonEBSCSIDriverPolicy = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
  }
}

variable "node_iam_role_attach_cni_policy" {
  description = "Whether to attach AmazonEKS_CNI_Policy to the Karpenter node IAM role. Set to false only after the aws-node DaemonSet has its own IRSA or Pod Identity role, otherwise new nodes cannot assign pod IPs or join the cluster."
  type        = bool
  default     = true
}
