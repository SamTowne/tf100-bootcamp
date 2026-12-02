resource "aws_sns_topic" "notifications" {
  name = var.topic_name
}

resource "aws_sqs_queue" "inbox" {
  name                       = var.queue_name
  visibility_timeout_seconds = 30
}

resource "aws_sns_topic_subscription" "inbox" {
  topic_arn = aws_sns_topic.notifications.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.inbox.arn
}
