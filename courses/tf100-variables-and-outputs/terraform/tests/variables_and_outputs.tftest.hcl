mock_provider "aws" {}

run "uses_inputs_and_exposes_outputs" {
  command = apply

  variables {
    bucket_name = "tf100-variables"
    environment = "training"
    team        = "platform"
  }

  assert {
    condition     = aws_s3_bucket.lab.bucket == "tf100-variables"
    error_message = "The bucket must use the configured bucket_name."
  }

  assert {
    condition = (
      aws_s3_bucket.lab.tags["Course"] == "tf100-variables-and-outputs" &&
      aws_s3_bucket.lab.tags["Environment"] == "training" &&
      aws_s3_bucket.lab.tags["Team"] == "platform"
    )
    error_message = "The bucket tags must combine fixed and input-driven values."
  }

  assert {
    condition     = output.bucket_name == "tf100-variables"
    error_message = "bucket_name output must expose the resource name."
  }

  assert {
    condition     = output.bucket_arn == aws_s3_bucket.lab.arn
    error_message = "bucket_arn output must expose the bucket ARN."
  }

  assert {
    condition     = output.bucket_tags["Environment"] == "training"
    error_message = "bucket_tags output must expose the configured environment."
  }
}

run "rejects_short_bucket_names" {
  command = plan

  variables {
    bucket_name = "ab"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_invalid_bucket_characters" {
  command = plan

  variables {
    bucket_name = "Invalid_Name"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_empty_team" {
  command = plan

  variables {
    bucket_name = "tf100-variables"
    team        = "   "
  }

  expect_failures = [var.team]
}
