variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project identifier used as the naming prefix"
  type        = string
  default     = "secure-baseline"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets, one per AZ"
  type        = list(string)
  default     = ["10.20.0.0/24", "10.20.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets, one per AZ"
  type        = list(string)
  default     = ["10.20.10.0/24", "10.20.11.0/24"]
}

variable "az_count" {
  description = "Number of availability zones to spread subnets across"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "EC2 instance type for the private workload host"
  type        = string
  default     = "t3.micro"
}

variable "enable_aws_config" {
  description = "Turn on AWS Config with a baseline set of managed rules (bonus)"
  type        = bool
  default     = true
}

variable "alarm_email" {
  description = "Optional email subscribed to the unauthorized-activity alarm. Empty disables the subscription."
  type        = string
  default     = ""
}
