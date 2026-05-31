# Provider settings left untouched per the task constraints - same region, no
# version pin added.
provider "aws" {
  region = "us-east-1"
}

# Used to make the bucket name globally unique without an extra provider.
data "aws_caller_identity" "current" {}

locals {
  # "my-super-cool-bucket" is almost certainly taken account-wide - suffixing
  # the account id keeps the name unique and the apply repeatable.
  bucket_name = "${var.bucket_base_name}-${data.aws_caller_identity.current.account_id}"
}

# -----------------------------------------------------------------------------
# S3 bucket
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "my_bucket" {
  bucket = local.bucket_name
}

# The old config set `acl = "private"` inline. That argument is gone in current
# AWS provider versions (ACLs are disabled by default), so it broke the apply.
# Buckets are private by default now; this block just makes that explicit and
# blocks any accidental public access.
resource "aws_s3_bucket_public_access_block" "my_bucket" {
  bucket = aws_s3_bucket.my_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# -----------------------------------------------------------------------------
# Lambda deployment package
# -----------------------------------------------------------------------------

# The original referenced lambda_function_payload.zip but nothing ever built or
# uploaded it, so the function had no code to run. Zip the handler at plan time.
# handler.py lives in the sibling lambda/ folder per the project layout.
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "${path.module}/../lambda/handler.py"
  output_path = "${path.module}/build/lambda_function_payload.zip"
}

# Upload the package to the bucket at the key the function expects. source_hash
# makes the upload idempotent - it only re-uploads when the code actually changes.
resource "aws_s3_object" "lambda_zip" {
  bucket      = aws_s3_bucket.my_bucket.id
  key         = "lambda_function_payload.zip"
  source      = data.archive_file.lambda.output_path
  source_hash = data.archive_file.lambda.output_base64sha256
}

# -----------------------------------------------------------------------------
# IAM role for the function
# -----------------------------------------------------------------------------

resource "aws_iam_role" "iam_for_lambda" {
  name = "iam_for_lambda"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# The role had a trust policy but no permissions, so the function couldn't even
# write logs. This managed policy grants the CloudWatch Logs access every Lambda
# needs.
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Least-privilege access to the one bucket the function works with - it stores
# data there, so it needs PutObject (GetObject for read-backs).
resource "aws_iam_role_policy" "lambda_s3" {
  name = "lambda-s3-access"
  role = aws_iam_role.iam_for_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:GetObject"]
      Resource = "${aws_s3_bucket.my_bucket.arn}/*"
    }]
  })
}

# -----------------------------------------------------------------------------
# Lambda function
# -----------------------------------------------------------------------------

resource "aws_lambda_function" "my_lambda" {
  function_name = var.lambda_function_name

  s3_bucket = aws_s3_bucket.my_bucket.id
  s3_key    = aws_s3_object.lambda_zip.key

  handler = "handler.handler"
  runtime = var.lambda_runtime

  role = aws_iam_role.iam_for_lambda.arn

  # Tells Lambda to pick up a new package when the code changes - without this
  # the function would keep running the first version uploaded.
  source_code_hash = data.archive_file.lambda.output_base64sha256

  # Hand the bucket name to the code instead of hardcoding it.
  environment {
    variables = {
      DATA_BUCKET = aws_s3_bucket.my_bucket.id
    }
  }

  # Make sure the code object and log permissions exist before the function does.
  depends_on = [
    aws_s3_object.lambda_zip,
    aws_iam_role_policy_attachment.lambda_logs,
  ]
}
