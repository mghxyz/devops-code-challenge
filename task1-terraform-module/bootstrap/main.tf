# Pull the account id so we can derive a globally unique bucket name when the
# caller does not pass one explicitly.
data "aws_caller_identity" "current" {}

locals {
  # S3 bucket names are global, so the account id keeps it collision-free.
  state_bucket_name = var.state_bucket_name != "" ? var.state_bucket_name : "${var.project_name}-tfstate-${data.aws_caller_identity.current.account_id}"
}

# --- Remote state bucket -----------------------------------------------------

resource "aws_s3_bucket" "state" {
  bucket = local.state_bucket_name

  # State files are the source of truth for the infra - don't let a stray
  # destroy wipe them out.
  lifecycle {
    prevent_destroy = true
  }
}

# Keep a history of every state revision so we can roll back a bad apply.
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt state at rest - it routinely contains secrets and resource metadata.
resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# State should never be public under any circumstances.
resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- State lock table --------------------------------------------------------

# DynamoDB gives us the advisory lock so two engineers can't apply at once.
resource "aws_dynamodb_table" "lock" {
  name         = var.lock_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
