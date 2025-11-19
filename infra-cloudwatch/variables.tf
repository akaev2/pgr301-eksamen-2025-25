variable "region" {
  description = "AWS region for CloudWatch resources"
  type        = string
  default     = "eu-west-1"
}

variable "namespace" {
  description = "CloudWatch namespace used by the app metrics (must match MetricsConfig.java)"
  type        = string
  default     = "kandidat25"
}

variable "alert_email" {
  description = "Email address that should receive CloudWatch alarm notifications"
  type        = string

  validation {
    condition     = length(var.alert_email) > 3
    error_message = "Provide a valid alert email address."
  }
}

variable "latency_threshold_seconds" {
  description = "Average latency (seconds) over the period that should trigger the alarm"
  type        = number
  default     = 5
}
