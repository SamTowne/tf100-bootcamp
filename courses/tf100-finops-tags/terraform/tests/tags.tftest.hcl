mock_provider "aws" {}

run "applies_standard_tags" {
  command = apply

  assert {
    condition = alltrue([
      for k in ["Application", "CostCenter", "Environment", "ManagedBy", "Owner"] :
      contains(keys(aws_s3_bucket.reports.tags), k)
    ])
    error_message = "The bucket must carry every standard cost-allocation tag."
  }

  assert {
    condition     = output.tags["CostCenter"] == "PL-1234"
    error_message = "The CostCenter tag must come from cost_center."
  }

  assert {
    condition     = output.tags["Course"] == "tf100-finops-tags"
    error_message = "Extra tags must be merged into the result."
  }
}

run "standard_tags_win_over_extra_tags" {
  command = plan

  module {
    source = "./modules/tags"
  }

  variables {
    application = "app"
    environment = "dev"
    cost_center = "PL-1234"
    owner       = "platform"
    extra_tags  = { Owner = "someone-else" }
  }

  assert {
    condition     = output.tags["Owner"] == "platform"
    error_message = "Extra tags must not override standard tags."
  }
}

run "rejects_malformed_cost_center" {
  command = plan

  module {
    source = "./modules/tags"
  }

  variables {
    application = "app"
    environment = "dev"
    cost_center = "1234"
    owner       = "platform"
  }

  expect_failures = [var.cost_center]
}

run "rejects_unknown_environment" {
  command = plan

  module {
    source = "./modules/tags"
  }

  variables {
    application = "app"
    environment = "sandbox"
    cost_center = "PL-1234"
    owner       = "platform"
  }

  expect_failures = [var.environment]
}
