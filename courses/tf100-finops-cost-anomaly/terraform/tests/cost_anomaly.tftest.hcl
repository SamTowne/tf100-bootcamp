mock_provider "aws" {
  mock_resource "aws_ce_anomaly_monitor" {
    defaults = {
      arn = "arn:aws:ce::000000000000:anomalymonitor/mock"
    }
  }

  mock_resource "aws_sns_topic" {
    defaults = {
      arn = "arn:aws:sns:us-east-1:000000000000:mock"
    }
  }
}

run "creates_monitor_and_subscription" {
  command = apply

  assert {
    condition     = aws_ce_anomaly_monitor.services.monitor_dimension == "SERVICE"
    error_message = "The monitor must track anomalies per AWS service."
  }

  assert {
    condition     = aws_ce_anomaly_subscription.immediate.frequency == "IMMEDIATE"
    error_message = "The subscription must send immediate alerts."
  }

  assert {
    condition     = one(aws_ce_anomaly_subscription.immediate.subscriber).type == "SNS"
    error_message = "Alerts must be delivered to SNS."
  }
}

run "rejects_non_positive_threshold" {
  command = plan

  variables {
    threshold_usd = 0
  }

  expect_failures = [var.threshold_usd]
}
