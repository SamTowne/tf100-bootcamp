output "function_name" {
  description = "Name of the local Lambda function."
  value       = aws_lambda_function.python.function_name
}

output "handler" {
  description = "Python module and function used by Lambda."
  value       = aws_lambda_function.python.handler
}

output "runtime" {
  description = "Lambda runtime image family."
  value       = aws_lambda_function.python.runtime
}
