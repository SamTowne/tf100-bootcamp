resource "aws_s3_bucket" "tracked" {
  bucket = var.bucket_name

  tags = {
    Course      = "tf100-state-and-drift"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
