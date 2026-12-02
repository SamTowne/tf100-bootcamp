output "table_name" {
  description = "DynamoDB table used for the foundations lab."
  value       = aws_dynamodb_table.items.name
}

output "table_arn" {
  description = "ARN of the locally emulated DynamoDB table."
  value       = aws_dynamodb_table.items.arn
}

output "partition_key" {
  description = "The table's string partition key."
  value       = aws_dynamodb_table.items.hash_key
}
