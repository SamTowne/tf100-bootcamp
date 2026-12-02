variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "log_group_name" {
  description = "Name of the local CloudWatch log group."
  type        = string
  default     = "tf100-cloudwatch-logs"

  validation {
    condition     = length(var.log_group_name) >= 1 && length(var.log_group_name) <= 512
    error_message = "log_group_name must contain 1-512 characters."
  }
}

variable "log_stream_name" {
  description = "Name of the local CloudWatch log stream."
  type        = string
  default     = "learner-events"

  validation {
    condition     = length(var.log_stream_name) >= 1 && length(var.log_stream_name) <= 512
    error_message = "log_stream_name must contain 1-512 characters."
  }
}
