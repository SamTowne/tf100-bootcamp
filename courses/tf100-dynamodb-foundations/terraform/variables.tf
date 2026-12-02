variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "table_name" {
  description = "DynamoDB table name used for the foundations lab."
  type        = string
  default     = "tf100-foundations"

  validation {
    condition     = length(var.table_name) >= 3 && length(var.table_name) <= 255 && can(regex("^[A-Za-z0-9_.-]+$", var.table_name))
    error_message = "table_name must be 3-255 characters and contain only letters, numbers, underscores, periods, and hyphens."
  }
}
