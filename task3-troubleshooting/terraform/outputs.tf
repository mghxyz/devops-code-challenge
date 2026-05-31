output "bucket_name" {
  description = "Name of the S3 bucket the function reads and writes"
  value       = aws_s3_bucket.my_bucket.id
}

output "lambda_function_name" {
  description = "Name of the deployed Lambda function"
  value       = aws_lambda_function.my_lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN of the deployed Lambda function"
  value       = aws_lambda_function.my_lambda.arn
}
