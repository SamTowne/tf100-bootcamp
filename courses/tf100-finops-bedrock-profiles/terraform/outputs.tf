output "profile_arn" {
  description = "ARN to pass as modelId when invoking the model."
  value       = aws_bedrock_inference_profile.team.arn
}

output "profile_name" {
  description = "Name of the application inference profile."
  value       = aws_bedrock_inference_profile.team.name
}

output "tags" {
  description = "Cost-allocation tags on the profile."
  value       = aws_bedrock_inference_profile.team.tags
}
