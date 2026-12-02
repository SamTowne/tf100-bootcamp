mock_provider "aws" {}

run "defines_resource_based_object_read" {
  command = apply

  variables {
    bucket_name = "tf100-s3-bucket-policy"
  }

  assert {
    condition     = aws_s3_bucket.policy_lab.bucket == "tf100-s3-bucket-policy"
    error_message = "The policy lab must use the configured bucket name."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.policy_lab.block_public_policy == false
    error_message = "The lab bucket must allow a resource-based policy to be attached."
  }

  assert {
    condition = (
      jsondecode(aws_s3_bucket_policy.object_read.policy).Statement[0].Effect == "Allow" &&
      jsondecode(aws_s3_bucket_policy.object_read.policy).Statement[0].Principal == "*" &&
      jsondecode(aws_s3_bucket_policy.object_read.policy).Statement[0].Action == "s3:GetObject"
    )
    error_message = "The policy must allow GetObject for the wildcard principal."
  }

  assert {
    condition     = jsondecode(aws_s3_bucket_policy.object_read.policy).Statement[0].Resource == "arn:aws:s3:::tf100-s3-bucket-policy/*"
    error_message = "The policy resource scope must cover objects under the local bucket."
  }

  assert {
    condition     = jsondecode(aws_s3_bucket_policy.object_read.policy).Statement[0].Condition.IpAddress["aws:SourceIp"] == "127.0.0.1/32"
    error_message = "The policy must include an explicit loopback source boundary."
  }

  assert {
    condition     = output.bucket_name == "tf100-s3-bucket-policy"
    error_message = "The bucket_name output must return the local bucket."
  }
}

run "rejects_invalid_bucket_name" {
  command = plan

  variables {
    bucket_name = "Invalid_Bucket"
  }

  expect_failures = [var.bucket_name]
}
