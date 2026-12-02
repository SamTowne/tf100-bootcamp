mock_provider "aws" {
  mock_resource "aws_iam_policy" {
    defaults = {
      arn = "arn:aws:iam::123456789012:policy/tf100-s3-reader-policy"
    }
  }
}

run "defines_least_privilege_identity_policy" {
  command = apply

  variables {
    bucket_name = "tf100-iam-policy-basics"
    role_name   = "tf100-s3-reader"
    policy_name = "tf100-s3-reader-policy"
  }

  assert {
    condition     = aws_s3_bucket.reader_scope.bucket == "tf100-iam-policy-basics"
    error_message = "The policy scope must use the configured local bucket."
  }

  assert {
    condition     = aws_iam_policy.s3_reader.name == "tf100-s3-reader-policy"
    error_message = "The managed identity policy must use the configured name."
  }

  assert {
    condition = (
      jsondecode(aws_iam_policy.s3_reader.policy).Statement[0].Action == "s3:ListBucket" &&
      jsondecode(aws_iam_policy.s3_reader.policy).Statement[0].Resource == "arn:aws:s3:::tf100-iam-policy-basics"
    )
    error_message = "ListBucket must be limited to the training bucket ARN."
  }

  assert {
    condition = (
      jsondecode(aws_iam_policy.s3_reader.policy).Statement[1].Action == "s3:GetObject" &&
      jsondecode(aws_iam_policy.s3_reader.policy).Statement[1].Resource == "arn:aws:s3:::tf100-iam-policy-basics/*"
    )
    error_message = "GetObject must be limited to objects in the training bucket."
  }

  assert {
    condition     = aws_iam_role_policy_attachment.s3_reader.role == "tf100-s3-reader"
    error_message = "The identity policy must attach to the configured role."
  }

  assert {
    condition     = output.identity_policy_arn == aws_iam_policy.s3_reader.arn
    error_message = "The policy ARN output must identify the attached managed policy."
  }
}

run "defines_lambda_role_trust" {
  command = apply

  variables {
    role_name = "tf100-s3-reader"
  }

  assert {
    condition = (
      jsondecode(aws_iam_role.s3_reader.assume_role_policy).Statement[0].Effect == "Allow" &&
      jsondecode(aws_iam_role.s3_reader.assume_role_policy).Statement[0].Principal.Service == "lambda.amazonaws.com" &&
      jsondecode(aws_iam_role.s3_reader.assume_role_policy).Statement[0].Action == "sts:AssumeRole"
    )
    error_message = "The role trust must allow Lambda to assume the reader role."
  }

  assert {
    condition     = output.role_name == "tf100-s3-reader"
    error_message = "The role_name output must return the configured role."
  }
}

run "rejects_invalid_bucket_name" {
  command = plan

  variables {
    bucket_name = "Invalid_Bucket"
  }

  expect_failures = [var.bucket_name]
}
