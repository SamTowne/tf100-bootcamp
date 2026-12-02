mock_provider "aws" {}

run "root_module_uses_tagged_bucket_module" {
  command = apply

  variables {
    bucket_name = "tf100-module-reuse"
    environment = "training"
    team        = "platform"
  }

  assert {
    condition     = module.tagged_bucket.bucket_name == "tf100-module-reuse"
    error_message = "The module must receive the configured bucket name."
  }

  assert {
    condition = (
      module.tagged_bucket.bucket_tags["Course"] == "tf100-module-reuse" &&
      module.tagged_bucket.bucket_tags["Environment"] == "training" &&
      module.tagged_bucket.bucket_tags["Team"] == "platform"
    )
    error_message = "The module must apply caller values and fixed tags."
  }

  assert {
    condition     = output.module_bucket_name == "tf100-module-reuse"
    error_message = "The root output must forward the module bucket name."
  }

  assert {
    condition     = output.module_bucket_arn == module.tagged_bucket.bucket_arn
    error_message = "The root output must forward the module bucket ARN."
  }

  assert {
    condition     = output.module_bucket_tags["Environment"] == "training"
    error_message = "The root output must forward module tags."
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
    bucket_name = "tf100-module-reuse"
    team        = "   "
  }

  expect_failures = [var.team]
}
