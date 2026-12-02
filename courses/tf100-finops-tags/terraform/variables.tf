variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Name of the tagged S3 bucket."
  type        = string
  default     = "tf100-finops-tags"
}

variable "application" {
  description = "Application or workload name."
  type        = string
  default     = "cost-reports"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "training"
}

variable "cost_center" {
  description = "Finance cost center, for example PL-1234."
  type        = string
  default     = "PL-1234"
}

variable "owner" {
  description = "Team that owns the resources."
  type        = string
  default     = "platform"
}
