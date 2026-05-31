variable "name_prefix" {
  description = "Prefix applied to every resource name in this module"
  type        = string
}

variable "managed_rules" {
  description = "AWS Config managed rule identifiers to enable"
  type        = list(string)
  default = [
    "ENCRYPTED_VOLUMES",
    "S3_BUCKET_PUBLIC_READ_PROHIBITED",
    "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED",
    "VPC_FLOW_LOGS_ENABLED",
    "CLOUD_TRAIL_ENCRYPTION_ENABLED",
    "IAM_ROOT_ACCESS_KEY_CHECK",
    "ROOT_ACCOUNT_MFA_ENABLED",
    "RESTRICTED_INCOMING_TRAFFIC",
  ]
}

variable "tags" {
  description = "Tags merged onto every resource"
  type        = map(string)
  default     = {}
}
