locals {
  metric_namespace = "${var.name_prefix}/Security"
  metric_name      = "UnauthorizedApiCalls"
}

# Topic the alarm publishes to. Encrypted with the AWS-managed SNS key.
resource "aws_sns_topic" "alerts" {
  name              = "${var.name_prefix}-security-alerts"
  kms_master_key_id = "alias/aws/sns"

  tags = var.tags
}

resource "aws_sns_topic_subscription" "email" {
  count = var.alarm_email != "" ? 1 : 0

  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# Count any event that came back AccessDenied or UnauthorizedOperation - this is
# the classic "someone is poking at things they shouldn't" signal.
resource "aws_cloudwatch_log_metric_filter" "unauthorized" {
  name           = "${var.name_prefix}-unauthorized-api-calls"
  log_group_name = var.log_group_name
  pattern        = "{ ($.errorCode = \"*UnauthorizedOperation\") || ($.errorCode = \"AccessDenied*\") }"

  metric_transformation {
    name          = local.metric_name
    namespace     = local.metric_namespace
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_metric_alarm" "unauthorized" {
  alarm_name          = "${var.name_prefix}-unauthorized-api-calls"
  alarm_description   = "Fires when unauthorized or access-denied API calls show up in CloudTrail"
  namespace           = local.metric_namespace
  metric_name         = local.metric_name
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]

  tags = var.tags
}
