mock_provider "aws" {}

run "creates_tagged_profile" {
  command = apply

  assert {
    condition     = aws_bedrock_inference_profile.team.name == "tf100-finops-team-profile"
    error_message = "The profile must use the configured name."
  }

  assert {
    condition     = output.tags["CostCenter"] == "PL-1234" && output.tags["Team"] == "platform"
    error_message = "The profile must carry cost-attribution tags."
  }
}

run "rejects_non_bedrock_source" {
  command = plan

  variables {
    source_profile_arn = "arn:aws:s3:::bucket"
  }

  expect_failures = [var.source_profile_arn]
}
