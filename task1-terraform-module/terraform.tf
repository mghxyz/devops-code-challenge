terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Remote state on S3 with DynamoDB locking. The concrete bucket/table values
  # are kept out of source and passed at init time:
  #   terraform init -backend-config=backend.hcl
  backend "s3" {
    key     = "task1/terraform.tfstate"
    encrypt = true
  }
}
