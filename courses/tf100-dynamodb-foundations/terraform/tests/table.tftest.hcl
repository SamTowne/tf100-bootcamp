mock_provider "aws" {}

run "creates_a_simple_on_demand_table" {
  command = apply

  variables {
    table_name = "tf100-foundations"
  }

  assert {
    condition = (
      aws_dynamodb_table.items.name == "tf100-foundations" &&
      aws_dynamodb_table.items.billing_mode == "PAY_PER_REQUEST" &&
      aws_dynamodb_table.items.hash_key == "pk"
    )
    error_message = "The lab table must use its configured name, on-demand billing, and pk partition key."
  }

  assert {
    condition = (
      one(aws_dynamodb_table.items.attribute).name == "pk" &&
      one(aws_dynamodb_table.items.attribute).type == "S"
    )
    error_message = "The table partition key must be declared as a string attribute."
  }

  assert {
    condition     = output.table_name == "tf100-foundations" && output.partition_key == "pk"
    error_message = "The outputs must identify the configured table and its partition key."
  }
}

run "rejects_invalid_table_names" {
  command = plan

  variables {
    table_name = "invalid/table"
  }

  expect_failures = [var.table_name]
}
