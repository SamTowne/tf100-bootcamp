output "module_bucket_name" {
  description = "Bucket name returned by the tagged_bucket module."
  value       = module.tagged_bucket.bucket_name
}

output "module_bucket_arn" {
  description = "Bucket ARN returned by the tagged_bucket module."
  value       = module.tagged_bucket.bucket_arn
}

output "module_bucket_tags" {
  description = "Tags returned by the tagged_bucket module."
  value       = module.tagged_bucket.bucket_tags
}
