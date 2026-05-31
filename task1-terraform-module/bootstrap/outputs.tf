output "state_bucket_name" {
  description = "Name of the S3 bucket holding remote state - feed this into backend.hcl"
  value       = aws_s3_bucket.state.id
}

output "lock_table_name" {
  description = "Name of the DynamoDB lock table - feed this into backend.hcl"
  value       = aws_dynamodb_table.lock.name
}
