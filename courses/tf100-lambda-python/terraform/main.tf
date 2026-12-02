resource "aws_iam_role" "lambda" {
  name = "${var.function_name}-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Course    = "tf100-lambda-python"
    ManagedBy = "Terraform"
  }
}

resource "aws_lambda_function" "python" {
  function_name    = var.function_name
  role             = aws_iam_role.lambda.arn
  filename         = "${path.module}/../dist/function.zip"
  source_code_hash = filebase64sha256("${path.module}/../dist/function.zip")
  handler          = "handler.handler"
  runtime          = "python3.12"
  architectures    = ["x86_64"]
  memory_size      = 128
  timeout          = 10

  environment {
    variables = {
      COURSE = "tf100-lambda-python"
    }
  }

  tags = {
    Course    = "tf100-lambda-python"
    ManagedBy = "Terraform"
  }
}
