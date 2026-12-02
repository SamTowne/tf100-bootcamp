module "tagged_bucket" {
  source = "./modules/tagged_bucket"

  bucket_name = var.bucket_name
  environment = var.environment
  team        = var.team
  course      = "tf100-module-reuse"
}
