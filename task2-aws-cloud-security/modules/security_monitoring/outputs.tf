output "sns_topic_arn" {
  description = "ARN of the SNS topic the alarm publishes to"
  value       = aws_sns_topic.alerts.arn
}

output "alarm_name" {
  description = "Name of the unauthorized-activity alarm"
  value       = aws_cloudwatch_metric_alarm.unauthorized.alarm_name
}
