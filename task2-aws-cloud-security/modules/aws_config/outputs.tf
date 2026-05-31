output "recorder_name" {
  description = "Name of the Config configuration recorder"
  value       = aws_config_configuration_recorder.main.name
}

output "bucket_name" {
  description = "Name of the Config delivery bucket"
  value       = aws_s3_bucket.config.id
}

output "enabled_rules" {
  description = "Managed rules that were enabled"
  value       = [for r in aws_config_config_rule.managed : r.name]
}
