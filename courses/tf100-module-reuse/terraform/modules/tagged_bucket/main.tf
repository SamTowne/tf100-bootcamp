resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name

  tags = {
    Course      = var.course
    Environment = var.environment
    ManagedBy   = "Terraform"
    Team        = var.team
  }
}
