# Bootstrap runs with local state on purpose - it builds the S3 bucket and
# DynamoDB table that the main configuration later uses for its remote backend.
# Chicken-and-egg: you can't store state remotely before the backend exists.
terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
      Component = "tf-state-backend"
    }
  }
}
