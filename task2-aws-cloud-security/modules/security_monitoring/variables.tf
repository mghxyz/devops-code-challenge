variable "name_prefix" {
  description = "Prefix applied to every resource name in this module"
  type        = string
}

variable "log_group_name" {
  description = "CloudWatch log group carrying CloudTrail events to watch"
  type        = string
}

variable "alarm_email" {
  description = "Email to notify. Empty string skips the subscription."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags merged onto every resource"
  type        = map(string)
  default     = {}
}
