resource "aws_s3_bucket" "policy_lab" {
  bucket = var.bucket_name

  tags = {
    Course    = "tf100-iam-s3-bucket-policies"
    ManagedBy = "Terraform"
  }
}

resource "aws_s3_bucket_public_access_block" "policy_lab" {
  bucket = aws_s3_bucket.policy_lab.id

  block_public_acls       = true
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "object_read" {
  bucket = aws_s3_bucket.policy_lab.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowLocalReadOfObjects"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "arn:aws:s3:::${var.bucket_name}/*"
        Condition = {
          IpAddress = {
            "aws:SourceIp" = "127.0.0.1/32"
          }
        }
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.policy_lab]
}
