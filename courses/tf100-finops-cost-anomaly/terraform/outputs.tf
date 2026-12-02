output "monitor_arn" {
  description = "ARN of the anomaly monitor."
  value       = aws_ce_anomaly_monitor.services.arn
}

output "subscription_arn" {
  description = "ARN of the anomaly subscription."
  value       = aws_ce_anomaly_subscription.immediate.arn
}

output "topic_arn" {
  description = "ARN of the alert topic."
  value       = aws_sns_topic.alerts.arn
}
