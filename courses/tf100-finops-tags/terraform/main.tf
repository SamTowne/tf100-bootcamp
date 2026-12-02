module "tags" {
  source = "./modules/tags"

  application = var.application
  environment = var.environment
  cost_center = var.cost_center
  owner       = var.owner
  extra_tags  = { Course = "tf100-finops-tags" }
}

resource "aws_s3_bucket" "reports" {
  bucket = var.bucket_name
  tags   = module.tags.tags
}
