variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Bucket resource scope for the least-privilege policy."
  type        = string
  default     = "tf100-iam-policy-basics"

  validation {
    condition = (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.bucket_name))
    )
    error_message = "bucket_name must be 3-63 characters, use lowercase letters, numbers, and hyphens, and start and end with a letter or number."
  }
}

variable "role_name" {
  description = "Name of the IAM role used in the role-trust exercise."
  type        = string
  default     = "tf100-s3-reader"
}

variable "policy_name" {
  description = "Name of the managed identity policy."
  type        = string
  default     = "tf100-s3-reader-policy"
}
