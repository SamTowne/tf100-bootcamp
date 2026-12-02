output "bucket_name" {
  description = "S3 bucket used for the state and drift lab."
  value       = aws_s3_bucket.tracked.bucket
}

output "managed_tags" {
  description = "Tags Terraform is configured to maintain."
  value       = aws_s3_bucket.tracked.tags
}
