variable "name_prefix" {
  description = "Prefix applied to every resource name in this module"
  type        = string
}

variable "log_retention_days" {
  description = "Retention for the CloudTrail CloudWatch log group"
  type        = number
  default     = 365
}

variable "tags" {
  description = "Tags merged onto every resource"
  type        = map(string)
  default     = {}
}
