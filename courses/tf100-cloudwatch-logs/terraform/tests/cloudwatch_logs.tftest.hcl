mock_provider "aws" {}

run "creates_group_and_stream" {
  command = apply

  variables {
    log_group_name  = "tf100-cloudwatch-logs"
    log_stream_name = "learner-events"
  }

  assert {
    condition     = aws_cloudwatch_log_group.course.name == "tf100-cloudwatch-logs"
    error_message = "The log group must use the configured name."
  }

  assert {
    condition     = aws_cloudwatch_log_group.course.retention_in_days == 7
    error_message = "The log group must retain events for seven days."
  }

  assert {
    condition     = aws_cloudwatch_log_stream.learner.log_group_name == "tf100-cloudwatch-logs"
    error_message = "The stream must belong to the configured log group."
  }

  assert {
    condition     = output.log_stream_name == "learner-events"
    error_message = "The log_stream_name output must identify the stream."
  }
}

run "rejects_empty_log_group_name" {
  command = plan

  variables {
    log_group_name = ""
  }

  expect_failures = [var.log_group_name]
}

run "rejects_empty_log_stream_name" {
  command = plan

  variables {
    log_stream_name = ""
  }

  expect_failures = [var.log_stream_name]
}
