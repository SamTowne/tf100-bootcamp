output "role_name" {
  description = "IAM role that receives the least-privilege policy."
  value       = aws_iam_role.s3_reader.name
}

output "identity_policy" {
  description = "Decoded managed identity policy."
  value       = jsondecode(aws_iam_policy.s3_reader.policy)
}

output "identity_policy_arn" {
  description = "ARN used to retrieve the managed identity policy through IAM."
  value       = aws_iam_policy.s3_reader.arn
}

output "role_trust_policy" {
  description = "Decoded role trust policy."
  value       = jsondecode(aws_iam_role.s3_reader.assume_role_policy)
}
