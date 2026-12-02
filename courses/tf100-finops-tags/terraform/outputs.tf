output "bucket_name" {
  description = "Name of the tagged bucket."
  value       = aws_s3_bucket.reports.bucket
}

output "tags" {
  description = "Cost-allocation tags produced by the tags module."
  value       = module.tags.tags
}
