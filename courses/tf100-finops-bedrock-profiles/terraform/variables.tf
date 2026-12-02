variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "profile_name" {
  description = "Name of the application inference profile."
  type        = string
  default     = "tf100-finops-team-profile"
}

variable "source_profile_arn" {
  description = "ARN of the system-defined inference profile or foundation model to copy."
  type        = string
  default     = "arn:aws:bedrock:us-east-1:000000000000:inference-profile/us.amazon.nova-lite-v1:0"

  validation {
    condition     = can(regex("^arn:aws:bedrock:", var.source_profile_arn))
    error_message = "source_profile_arn must be a Bedrock ARN."
  }
}

variable "team" {
  description = "Team charged for usage through this profile."
  type        = string
  default     = "platform"
}

variable "cost_center" {
  description = "Finance cost center, for example PL-1234."
  type        = string
  default     = "PL-1234"
}
