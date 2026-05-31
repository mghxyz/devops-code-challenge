variable "aws_region" {
  description = "Region where the state bucket and lock table live"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name - used to build the bucket and table names"
  type        = string
  default     = "devops-challenge"
}

variable "state_bucket_name" {
  description = "Globally unique name for the S3 state bucket. Leave empty to derive one from the account id."
  type        = string
  default     = ""
}

variable "lock_table_name" {
  description = "Name of the DynamoDB table used for state locking"
  type        = string
  default     = "terraform-state-lock"
}
