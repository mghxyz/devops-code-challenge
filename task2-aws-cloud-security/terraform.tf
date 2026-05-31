terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Local state for the challenge. In a real account this would point at an S3
  # backend with DynamoDB locking, exactly like Task 1 sets up.
}
