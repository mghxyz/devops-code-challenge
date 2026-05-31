output "trail_arn" {
  description = "ARN of the CloudTrail trail"
  value       = aws_cloudtrail.main.arn
}

output "bucket_name" {
  description = "Name of the S3 bucket storing the trail"
  value       = aws_s3_bucket.trail.id
}

output "log_group_name" {
  description = "CloudWatch log group the trail delivers to"
  value       = aws_cloudwatch_log_group.trail.name
}

output "kms_key_arn" {
  description = "ARN of the KMS key protecting the trail"
  value       = aws_kms_key.trail.arn
}
