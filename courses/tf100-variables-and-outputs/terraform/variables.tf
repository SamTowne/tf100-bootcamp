variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "S3 bucket name for the variables and outputs lab."
  type        = string

  validation {
    condition = (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.bucket_name))
    )
    error_message = "bucket_name must be 3-63 characters, use lowercase letters, numbers, and hyphens, and start and end with a letter or number."
  }
}

variable "environment" {
  description = "Environment tag value."
  type        = string
  default     = "training"
}

variable "team" {
  description = "Team tag value."
  type        = string
  default     = "platform"

  validation {
    condition     = length(trimspace(var.team)) > 0
    error_message = "team must contain at least one non-whitespace character."
  }
}
