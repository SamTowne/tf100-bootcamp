variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "topic_name" {
  description = "SNS topic name used for the notification lab."
  type        = string
  default     = "tf100-notifications"

  validation {
    condition     = length(var.topic_name) >= 1 && length(var.topic_name) <= 256 && can(regex("^[A-Za-z0-9_-]+$", var.topic_name))
    error_message = "topic_name must be 1-256 characters and contain only letters, numbers, underscores, and hyphens."
  }
}

variable "queue_name" {
  description = "SQS subscriber queue name used for the notification lab."
  type        = string
  default     = "tf100-notifications-inbox"

  validation {
    condition     = length(var.queue_name) >= 1 && length(var.queue_name) <= 80 && can(regex("^[A-Za-z0-9_-]+$", var.queue_name))
    error_message = "queue_name must be 1-80 characters and contain only letters, numbers, underscores, and hyphens."
  }
}
