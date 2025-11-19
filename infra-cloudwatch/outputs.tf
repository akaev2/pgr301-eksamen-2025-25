output "dashboard_name" {
  description = "Name of the CloudWatch dashboard"
  value       = aws_cloudwatch_dashboard.sentiment.dashboard_name
}

output "sns_topic_arn" {
  description = "SNS topic used for alerts"
  value       = aws_sns_topic.alerts.arn
}
