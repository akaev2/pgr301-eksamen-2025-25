output "bucket_name" {
  value       = aws_s3_bucket.sentiment_data.bucket
  description = "Navn på bucketen"
}

output "aws_region" {
  value       = var.aws_region
  description = "Region bucketen ligger i"
}

output "lifecycle_rule_id" {
  value       = aws_s3_bucket_lifecycle_configuration.midlertidig_policy.rule[0].id
  description = "ID for lifecycle-regelen som styrer midlertidig/"
}
