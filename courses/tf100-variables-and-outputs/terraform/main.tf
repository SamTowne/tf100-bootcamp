resource "aws_s3_bucket" "lab" {
  bucket = var.bucket_name

  tags = {
    Course      = "tf100-variables-and-outputs"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Team        = var.team
  }
}
