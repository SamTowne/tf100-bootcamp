output "bucket_name" {
  description = "S3 bucket name used for the website."
  value       = aws_s3_bucket.website.bucket
}

output "website_endpoint" {
  description = "Local HTTP endpoint for the Floci S3 static website."
  value       = "http://${var.bucket_name}.s3-website-${var.aws_region}.localhost:4566/"
}
