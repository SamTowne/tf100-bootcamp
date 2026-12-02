output "bucket_name" {
  description = "Local bucket that owns the resource-based policy."
  value       = aws_s3_bucket.policy_lab.bucket
}

output "object_policy" {
  description = "Decoded policy JSON with object-level access and the local source boundary."
  value       = jsondecode(aws_s3_bucket_policy.object_read.policy)
}
