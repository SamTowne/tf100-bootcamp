output "bucket_name" {
  description = "Name of the configured S3 bucket."
  value       = aws_s3_bucket.lab.bucket
}

output "bucket_arn" {
  description = "ARN of the S3 bucket."
  value       = aws_s3_bucket.lab.arn
}

output "bucket_tags" {
  description = "Tags applied to the S3 bucket."
  value       = aws_s3_bucket.lab.tags
}
