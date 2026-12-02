variable "application" {
  description = "Application or workload name."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["training", "dev", "staging", "prod"], var.environment)
    error_message = "environment must be training, dev, staging, or prod."
  }
}

variable "cost_center" {
  description = "Finance cost center that receives the charges."
  type        = string

  validation {
    condition     = can(regex("^[A-Z]{2}-[0-9]{4}$", var.cost_center))
    error_message = "cost_center must look like PL-1234."
  }
}

variable "owner" {
  description = "Team that owns the resource."
  type        = string
}

variable "extra_tags" {
  description = "Additional tags merged over the standard set."
  type        = map(string)
  default     = {}
}
