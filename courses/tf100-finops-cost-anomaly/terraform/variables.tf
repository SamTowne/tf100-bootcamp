variable "aws_region" {
  description = "AWS-shaped region used by the local Floci emulator."
  type        = string
  default     = "us-east-1"
}

variable "topic_name" {
  description = "Name of the SNS topic that receives anomaly alerts."
  type        = string
  default     = "tf100-cost-anomaly-alerts"
}

variable "monitor_name" {
  description = "Name of the per-service anomaly monitor."
  type        = string
  default     = "tf100-service-monitor"
}

variable "subscription_name" {
  description = "Name of the anomaly subscription."
  type        = string
  default     = "tf100-immediate-anomalies"
}

variable "threshold_usd" {
  description = "Minimum absolute anomaly impact in USD that triggers an alert."
  type        = number
  default     = 50

  validation {
    condition     = var.threshold_usd > 0
    error_message = "threshold_usd must be greater than zero."
  }
}
