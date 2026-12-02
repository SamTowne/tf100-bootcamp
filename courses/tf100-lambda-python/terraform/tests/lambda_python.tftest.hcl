mock_provider "aws" {
  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/tf100-lambda-python-role"
    }
  }
}

run "creates_python_function" {
  command = apply

  variables {
    function_name = "tf100-lambda-python"
  }

  assert {
    condition     = aws_lambda_function.python.function_name == "tf100-lambda-python"
    error_message = "The Lambda function must use the configured local name."
  }

  assert {
    condition     = aws_lambda_function.python.runtime == "python3.12"
    error_message = "The function must use the Python 3.12 runtime."
  }

  assert {
    condition     = aws_lambda_function.python.handler == "handler.handler"
    error_message = "The function must invoke handler.handler."
  }

  assert {
    condition     = aws_lambda_function.python.role == aws_iam_role.lambda.arn
    error_message = "The function must use the local test execution role."
  }

  assert {
    condition = (
      jsondecode(aws_iam_role.lambda.assume_role_policy).Statement[0].Principal.Service == "lambda.amazonaws.com" &&
      jsondecode(aws_iam_role.lambda.assume_role_policy).Statement[0].Action == "sts:AssumeRole"
    )
    error_message = "The execution role trust must allow the Lambda service to assume it."
  }

  assert {
    condition     = output.function_name == "tf100-lambda-python"
    error_message = "The function_name output must identify the deployed function."
  }
}

run "rejects_empty_function_name" {
  command = plan

  variables {
    function_name = ""
  }

  expect_failures = [var.function_name]
}

run "rejects_invalid_function_name" {
  command = plan

  variables {
    function_name = "not valid!"
  }

  expect_failures = [var.function_name]
}
