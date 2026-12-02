mock_provider "aws" {}

run "tracks_expected_bucket_tags" {
  command = apply

  variables {
    bucket_name = "tf100-state-drift"
  }

  assert {
    condition     = aws_s3_bucket.tracked.bucket == "tf100-state-drift"
    error_message = "The bucket must use the configured local name."
  }

  assert {
    condition = (
      aws_s3_bucket.tracked.tags["Course"] == "tf100-state-and-drift" &&
      aws_s3_bucket.tracked.tags["Environment"] == "training" &&
      aws_s3_bucket.tracked.tags["ManagedBy"] == "Terraform"
    )
    error_message = "The bucket must include the course, environment, and management tags."
  }

  assert {
    condition     = output.bucket_name == "tf100-state-drift"
    error_message = "The bucket_name output must return the configured name."
  }

  assert {
    condition     = output.managed_tags["Environment"] == "training"
    error_message = "The managed_tags output must report the desired environment."
  }
}

run "rejects_short_bucket_names" {
  command = plan

  variables {
    bucket_name = "ab"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_long_bucket_names" {
  command = plan

  variables {
    bucket_name = join("", [for _ in range(64) : "a"])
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
