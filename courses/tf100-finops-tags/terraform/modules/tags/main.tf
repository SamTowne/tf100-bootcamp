locals {
  standard_tags = {
    Application = var.application
    CostCenter  = var.cost_center
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }
}
