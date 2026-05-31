# --- Network -----------------------------------------------------------------

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.network.private_subnet_ids
}

# --- Compute -----------------------------------------------------------------

output "instance_id" {
  description = "ID of the private EC2 instance (connect via SSM Session Manager)"
  value       = module.compute.instance_id
}

output "instance_private_ip" {
  description = "Private IP of the instance"
  value       = module.compute.instance_private_ip
}

output "app_secret_arn" {
  description = "ARN of the Secrets Manager secret the instance can read"
  value       = module.compute.secret_arn
}

# --- Audit + monitoring ------------------------------------------------------

output "cloudtrail_arn" {
  description = "ARN of the CloudTrail trail"
  value       = module.cloudtrail.trail_arn
}

output "cloudtrail_bucket" {
  description = "S3 bucket storing CloudTrail logs"
  value       = module.cloudtrail.bucket_name
}

output "security_alert_topic_arn" {
  description = "SNS topic that receives unauthorized-activity alerts"
  value       = module.monitoring.sns_topic_arn
}

output "config_enabled_rules" {
  description = "AWS Config rules that were enabled (empty when Config is disabled)"
  value       = var.enable_aws_config ? module.config[0].enabled_rules : []
}
