mock_provider "aws" {
  mock_resource "aws_sns_topic" {
    defaults = {
      arn = "arn:aws:sns:us-east-1:123456789012:tf100-notifications"
    }
  }

  mock_resource "aws_sqs_queue" {
    defaults = {
      arn = "arn:aws:sqs:us-east-1:123456789012:tf100-notifications-inbox"
      url = "http://localhost:4566/123456789012/tf100-notifications-inbox"
    }
  }
}

run "connects_an_sqs_queue_to_the_topic" {
  command = apply

  variables {
    topic_name = "tf100-notifications"
    queue_name = "tf100-notifications-inbox"
  }

  assert {
    condition     = aws_sns_topic.notifications.name == "tf100-notifications"
    error_message = "The notification topic must use the configured local name."
  }

  assert {
    condition = (
      aws_sqs_queue.inbox.name == "tf100-notifications-inbox" &&
      aws_sqs_queue.inbox.visibility_timeout_seconds == 30
    )
    error_message = "The subscriber queue must use the configured name and a 30-second visibility timeout."
  }

  assert {
    condition = (
      aws_sns_topic_subscription.inbox.protocol == "sqs" &&
      aws_sns_topic_subscription.inbox.topic_arn == aws_sns_topic.notifications.arn &&
      aws_sns_topic_subscription.inbox.endpoint == aws_sqs_queue.inbox.arn
    )
    error_message = "The SQS queue must be subscribed to the configured SNS topic."
  }

  assert {
    condition = (
      output.topic_arn == aws_sns_topic.notifications.arn &&
      output.queue_url == aws_sqs_queue.inbox.url &&
      output.subscription_arn == aws_sns_topic_subscription.inbox.arn
    )
    error_message = "The outputs must identify the topic, queue, and connecting subscription."
  }
}

run "rejects_invalid_resource_names" {
  command = plan

  variables {
    topic_name = "invalid/topic"
  }

  expect_failures = [var.topic_name]
}
