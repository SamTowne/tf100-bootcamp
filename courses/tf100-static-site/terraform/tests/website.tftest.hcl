mock_provider "aws" {}

run "configures_static_website" {
  command = apply

  variables {
    bucket_name = "bootcamp-site"
  }

  assert {
    condition     = aws_s3_bucket.website.bucket == "bootcamp-site"
    error_message = "The website bucket must use the configured bucket name."
  }

  assert {
    condition     = aws_s3_bucket_website_configuration.website.index_document[0].suffix == "index.html"
    error_message = "The website must use index.html as its index document."
  }

  assert {
    condition = (
      anytrue([
        for rule in aws_s3_bucket_server_side_encryption_configuration.website.rule :
        anytrue([
          for encryption in rule.apply_server_side_encryption_by_default :
          encryption.sse_algorithm == "AES256"
        ])
      ])
    )
    error_message = "The bucket must use AES256 server-side encryption."
  }

  assert {
    condition = (
      aws_s3_bucket_public_access_block.website.block_public_acls &&
      !aws_s3_bucket_public_access_block.website.block_public_policy &&
      aws_s3_bucket_public_access_block.website.ignore_public_acls &&
      !aws_s3_bucket_public_access_block.website.restrict_public_buckets
    )
    error_message = "Public ACLs must be blocked while the website bucket policy remains effective."
  }

  assert {
    condition = (
      jsondecode(aws_s3_bucket_policy.website_read.policy).Statement[0].Effect == "Allow" &&
      jsondecode(aws_s3_bucket_policy.website_read.policy).Statement[0].Principal == "*" &&
      jsondecode(aws_s3_bucket_policy.website_read.policy).Statement[0].Action == "s3:GetObject" &&
      jsondecode(aws_s3_bucket_policy.website_read.policy).Statement[0].Resource == "${aws_s3_bucket.website.arn}/*"
    )
    error_message = "The bucket policy must allow public reads of website objects only."
  }

  assert {
    condition     = output.bucket_name == "bootcamp-site"
    error_message = "The bucket_name output must return the configured name."
  }

  assert {
    condition     = output.website_endpoint == "http://bootcamp-site.s3-website-us-east-1.localhost:4566/"
    error_message = "The website endpoint must use the configured bucket and default region."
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
