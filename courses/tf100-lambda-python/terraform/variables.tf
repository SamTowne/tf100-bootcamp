variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "function_name" {
  description = "Name of the local Lambda function."
  type        = string
  default     = "tf100-lambda-python"

  validation {
    condition     = can(regex("^[A-Za-z0-9-_]{1,64}$", var.function_name))
    error_message = "function_name must be 1-64 letters, numbers, hyphens, or underscores."
  }
}
