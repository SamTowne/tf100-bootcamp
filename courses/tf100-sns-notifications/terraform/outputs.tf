output "topic_arn" {
  description = "SNS topic ARN used for publishing."
  value       = aws_sns_topic.notifications.arn
}

output "queue_url" {
  description = "SQS queue URL used to receive and acknowledge notifications."
  value       = aws_sqs_queue.inbox.url
}

output "queue_arn" {
  description = "SQS queue ARN subscribed to the SNS topic."
  value       = aws_sqs_queue.inbox.arn
}

output "subscription_arn" {
  description = "SNS subscription ARN connecting the topic to the queue."
  value       = aws_sns_topic_subscription.inbox.arn
}
