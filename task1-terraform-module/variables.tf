variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project identifier used as the naming prefix"
  type        = string
  default     = "devops-challenge"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets, one per AZ"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets, one per AZ"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "az_count" {
  description = "How many availability zones to spread subnets across"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2
    error_message = "Need at least two AZs so the RDS subnet group is valid."
  }
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to reach the EC2 instance over SSH - lock this to your IP"
  type        = string
  default     = "0.0.0.0/0"
}

variable "db_engine_version" {
  description = "PostgreSQL engine version - verify availability with `aws rds describe-db-engine-versions` before applying"
  type        = string
  default     = "16.8"
}
