variable "bucket_name" {
  description = "S3 bucket name created by this module."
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
}

variable "team" {
  description = "Team tag value."
  type        = string

  validation {
    condition     = length(trimspace(var.team)) > 0
    error_message = "team must contain at least one non-whitespace character."
  }
}

variable "course" {
  description = "Course tag value."
  type        = string
  default     = "tf100-module-reuse"
}
