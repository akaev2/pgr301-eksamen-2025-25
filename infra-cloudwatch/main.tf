terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
  }
}

provider "aws" {
  region = var.region
}

resource "aws_sns_topic" "alerts" {
  name = "sentiment-alerts-${var.namespace}"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_dashboard" "sentiment" {
  dashboard_name = "sentiment-${var.namespace}"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Bedrock latency (avg seconds)"
          region = var.region
          view   = "timeSeries"
          period = 60
          metrics = [
            [var.namespace, "sentiment.analysis.duration.avg", { "stat" : "Average" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "Companies detected & total calls"
          region = var.region
          view   = "timeSeries"
          period = 60
          metrics = [
            [var.namespace, "sentiment.analysis.companies.gauge.value", { "stat" : "Average" }],
            [var.namespace, "sentiment.analysis.total.count", { "stat" : "Sum" }]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Confidence scores (p90)"
          region = var.region
          view   = "timeSeries"
          period = 60
          metrics = [
            [var.namespace, "sentiment.analysis.confidence.avg", { "stat" : "Average" }]
          ]
        }
      }
    ]
  })
}

resource "aws_cloudwatch_metric_alarm" "latency_high" {
  alarm_name          = "sentiment-duration-${var.namespace}-high"
  alarm_description   = "Alerts when average inference latency exceeds threshold; check Bedrock or downstream dependencies."
  namespace           = var.namespace
  metric_name         = "sentiment.analysis.duration.avg"
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 1
  threshold           = var.latency_threshold_seconds
  comparison_operator = "GreaterThanThreshold"

  alarm_actions = [aws_sns_topic.alerts.arn]
}
