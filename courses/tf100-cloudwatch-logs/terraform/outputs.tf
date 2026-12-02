output "log_group_name" {
  description = "Name of the local CloudWatch log group."
  value       = aws_cloudwatch_log_group.course.name
}

output "log_stream_name" {
  description = "Name of the local CloudWatch log stream."
  value       = aws_cloudwatch_log_stream.learner.name
}

output "retention_in_days" {
  description = "Configured local retention period."
  value       = aws_cloudwatch_log_group.course.retention_in_days
}
