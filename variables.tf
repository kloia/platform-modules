variable "cluster_name" {
  description = "MSK cluster the users belong to. Part of each secret's name."
  type        = string
}

variable "kms_key_arn" {
  description = "Customer-managed KMS key for the secrets. MSK rejects the Secrets Manager default key."
  type        = string
}

variable "usernames" {
  description = "SCRAM usernames to create, one secret each."
  type        = set(string)
}

variable "tags" {
  description = "Tags for the secrets."
  type        = map(string)
  default     = {}
}
