resource "aws_bedrock_inference_profile" "team" {
  name        = var.profile_name
  description = "Cost-attribution profile for ${var.team}."

  model_source {
    copy_from = var.source_profile_arn
  }

  tags = {
    CostCenter = var.cost_center
    Team       = var.team
    Course     = "tf100-finops-bedrock-profiles"
    ManagedBy  = "Terraform"
  }
}
