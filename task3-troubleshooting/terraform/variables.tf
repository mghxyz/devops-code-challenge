variable "bucket_base_name" {
  description = "Base name for the data bucket - the account id is appended for uniqueness"
  type        = string
  default     = "my-super-cool-bucket"
}

variable "lambda_function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "my_lambda"
}

variable "lambda_runtime" {
  description = "Lambda runtime - python3.8 is end-of-life, so default to a supported version"
  type        = string
  default     = "python3.12"
}
